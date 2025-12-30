import os
import json
import subprocess
import psycopg2
import traceback
import hashlib
from datetime import datetime, timedelta
from typing import Optional
from psycopg2.extras import RealDictCursor

from fastapi import FastAPI, Response, Query, HTTPException, BackgroundTasks, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordBearer, OAuth2PasswordRequestForm
from jose import JWTError, jwt
from passlib.context import CryptContext

# --- IMPORTS LOCAUX ---
try:
    from app.pdf.generator import generate_pdf
    from app.services.email import send_finops_report_email
except ImportError as e:
    print(f"⚠️ Warning: Certains modules locaux n'ont pas pu être chargés : {e}")

# --- CONFIGURATION SÉCURITÉ ---
SECRET_KEY = "6mZxL4dZMhrtyuL2fWjjCHTSKh43nNH+XaS/m9mS"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="api/auth/login")

# --- INITIALISATION ---
app = FastAPI(
    title="TerraCosts API",
    version="1.1.0",
    description="Backend FinOps pour l'analyse des coûts AWS"
)

# --- CONFIGURATION CORS ---
# Ajout de l'origine de production et locale
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"], # En développement, on autorise tout pour éviter les blocages
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

INVENTORY_DIR = "/app/data"
DB_URL = os.getenv("DATABASE_URL", "postgresql://terracosts:terracosts@terracosts-finops-postgres/terracosts")

# --- FONCTIONS UTILITAIRES ---

def db_query(query, params=None, fetchone=False):
    """Exécute une requête SQL de manière sécurisée."""
    try:
        conn = psycopg2.connect(DB_URL)
        cur = conn.cursor()
        cur.execute(query, params)
        if fetchone:
            result = cur.fetchone()
        else:
            result = cur.fetchall()
        cur.close()
        conn.close()
        return result
    except Exception as e:
        print(f"❌ Erreur DB Query: {e}")
        return None

def verify_password(plain_password, hashed_password):
    """Vérifie le mot de passe avec fallback SHA256 si Bcrypt échoue."""
    # 1. Tentative avec Bcrypt (Standard)
    try:
        if pwd_context.verify(plain_password, hashed_password):
            return True
    except Exception:
        pass
    
    # 2. Fallback avec SHA256 (Pour ton script de secours admin)
    sha256_hash = hashlib.sha256(plain_password.encode()).hexdigest()
    return sha256_hash == hashed_password

def create_access_token(data: dict):
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)

def read_json_safe(filename: str):
    path = os.path.join(INVENTORY_DIR, filename)
    if not os.path.exists(path):
        return [] if any(x in filename for x in ["rds", "tagging", "ebs"]) else {}
    try:
        with open(path, "r") as f:
            data = json.load(f)
            return data if data is not None else {}
    except Exception as e:
        print(f"❌ Erreur de lecture {filename}: {e}")
        return [] if any(x in filename for x in ["rds", "tagging", "ebs"]) else {}

def get_prices_from_db():
    try:
        conn = psycopg2.connect(DB_URL)
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute("SELECT instance_type, unit_price_hourly FROM aws_prices")
        rows = cur.fetchall()
        prices = {row['instance_type']: float(row['unit_price_hourly']) for row in rows}
        cur.close()
        conn.close()
        return prices
    except Exception as e:
        return {}

def run_terraform_scan():
    script_path = "/app/scripts/run.sh"
    if os.path.exists(script_path):
        subprocess.run(["bash", script_path], check=True)

# --- ENDPOINTS API ---

@app.get("/")
def read_root():
    return {"message": "TerraCosts API is running", "timestamp": datetime.utcnow().isoformat()}

@app.post("/api/auth/login")
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    # Recherche de l'utilisateur
    user = db_query("SELECT username, hashed_password FROM users WHERE username = %s", (form_data.username,), fetchone=True)

    if not user:
        raise HTTPException(status_code=400, detail="Utilisateur non trouvé")

    db_username, db_hashed_password = user

    # Vérification du mot de passe (Bcrypt ou SHA256)
    if not verify_password(form_data.password, db_hashed_password):
        raise HTTPException(status_code=400, detail="Mot de passe incorrect")

    # Génération du Token
    access_token = create_access_token(data={"sub": db_username})
    return {"access_token": access_token, "token_type": "bearer"}

@app.post("/api/scan")
async def trigger_scan(background_tasks: BackgroundTasks):
    background_tasks.add_task(run_terraform_scan)
    return {"status": "processing", "message": "Scan AWS lancé en arrière-plan."}

@app.get("/api/report")
def get_report():
    try:
        raw_ec2 = read_json_safe("ec2.json")
        rds_data = read_json_safe("rds.json") or []
        raw_tagging = read_json_safe("tagging_report.json") or []
        prices = get_prices_from_db()

        total_cost = 0
        ec2_processed = {}

        if isinstance(raw_ec2, dict):
            for instance_id, info in raw_ec2.items():
                if isinstance(info, dict):
                    i_type = info.get('type', 't3.micro')
                    hourly = prices.get(i_type, 0.01)
                    monthly = round(float(hourly) * 730, 2)
                    info['monthly_cost'] = monthly
                    total_cost += monthly
                    ec2_processed[instance_id] = info

        if isinstance(rds_data, list):
            total_cost += (len(rds_data) * 12.0)

        tagging_issues = []
        if not raw_tagging:
            tagging_issues = [{"resource_id": "✅ Statut", "reason": "Audit de tagging conforme"}]
        else:
            for issue in raw_tagging:
                if isinstance(issue, dict):
                    tagging_issues.append({
                        "resource_id": issue.get("resource_id", "N/A"),
                        "reason": issue.get("reason", "Tag manquant")
                    })

        score_val = {"global": 90}
        report_payload = {
            "last_scan": datetime.now().strftime("%d/%m/%Y %H:%M"),
            "total_cost": round(total_cost, 2),
            "score": score_val,
            "resources": {"ec2": ec2_processed, "rds": rds_data},
            "tagging_issues": tagging_issues,
            "details": {
                "score": score_val,
                "resources": {"ec2": ec2_processed, "rds": rds_data},
                "tagging_issues": tagging_issues
            }
        }
        return report_payload
    except Exception as e:
        print(f"🔥 CRITICAL ERROR: {traceback.format_exc()}")
        return {"error": str(e)}

@app.get("/api/report/pdf")
def get_report_pdf(lang: str = Query("fr", enum=["fr", "en"])):
    report = get_report()
    try:
        pdf = generate_pdf(report, lang)
        return Response(
            pdf,
            media_type="application/pdf",
            headers={"Content-Disposition": f'inline; filename="report-{lang}.pdf"'}
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Erreur PDF: {str(e)}")

@app.post("/api/send-report")
def trigger_email_report(recipient: Optional[str] = None):
    report_data = get_report()
    score = report_data.get("score", {}).get("global", 0)
    try:
        pdf_bytes = generate_pdf(report_data, lang="fr")
        result = send_finops_report_email(pdf_bytes, score, recipient)
        if result.get("status") == "success":
            return {"message": "Email envoyé avec succès"}
        else:
            raise HTTPException(status_code=500, detail=result.get("message"))
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
