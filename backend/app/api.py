import os
import json
import subprocess
import psycopg2
import traceback
import hashlib
import threading
import time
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
    version="1.2.0",
    description="Backend FinOps pour l'analyse des coûts AWS - Architect: Nader Setayesh"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

INVENTORY_DIR = "/app/data"
DB_URL = os.getenv("DATABASE_URL", "postgresql://terracosts:terracosts@terracosts-finops-postgres/terracosts")
SCRIPT_RUN = "/app/scripts/run.sh"  # Chemin interne au container
LOCK_FILE = "/tmp/terracost_scan.lock"

# --- FONCTIONS UTILITAIRES ---

def db_query(query, params=None, fetchone=False):
    try:
        conn = psycopg2.connect(DB_URL)
        cur = conn.cursor()
        cur.execute(query, params)
        result = None
        if cur.description:
            result = cur.fetchone() if fetchone else cur.fetchall()
        conn.commit()
        cur.close()
        conn.close()
        return result
    except Exception as e:
        print(f"❌ Erreur DB Query: {e}")
        return None

def verify_password(plain_password, hashed_password):
    sha256_hash = hashlib.sha256(plain_password.encode()).hexdigest()
    if sha256_hash == hashed_password: return True
    try:
        if pwd_context.verify(plain_password, hashed_password): return True
    except: pass
    return False

def create_access_token(data: dict):
    to_encode = data.copy()
    expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)

def read_json_safe(filename: str):
    path = os.path.join(INVENTORY_DIR, filename)
    if not os.path.exists(path):
        return [] if any(x in filename for x in ["rds", "tagging", "ebs", "waste"]) else {}
    try:
        with open(path, "r") as f:
            return json.load(f) or {}
    except:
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
    except: return {}

# --- FONCTION DE SCAN (EXÉCUTÉE EN BACKGROUND) ---

def run_terraform_scan_task():
    """Exécute le script run.sh et gère le fichier de verrouillage."""
    if os.path.exists(LOCK_FILE):
        if time.time() - os.path.getmtime(LOCK_FILE) > 600: # Timeout 10min
            os.remove(LOCK_FILE)
        else:
            print("⚠️ Scan déjà en cours, annulation de la tâche de fond.")
            return

    try:
        with open(LOCK_FILE, "w") as f: f.write("locked")
        print(f"🚀 Démarrage du scan : {SCRIPT_RUN}")
        subprocess.run(["/bin/bash", SCRIPT_RUN], check=True, capture_output=True, text=True)
        print("✅ Scan et synchronisation terminés avec succès.")
    except Exception as e:
        print(f"❌ Erreur pendant le scan : {e}")
    finally:
        if os.path.exists(LOCK_FILE): os.remove(LOCK_FILE)

# --- ENDPOINTS API ---

@app.get("/")
def read_root():
    return {"message": "TerraCosts API is running", "architect": "Nader Setayesh", "timestamp": datetime.utcnow().isoformat()}

@app.post("/api/auth/login")
async def login(form_data: OAuth2PasswordRequestForm = Depends()):
    user = db_query("SELECT username, hashed_password FROM users WHERE username = %s", (form_data.username,), fetchone=True)
    if not user or not verify_password(form_data.password, user[1]):
        raise HTTPException(status_code=401, detail="Identifiants invalides.")
    return {"access_token": create_access_token(data={"sub": user[0]}), "token_type": "bearer"}

@app.post("/api/scan")
@app.post("/api/send-report") # Double mapping pour éviter les 404 du Dashboard
async def trigger_scan(background_tasks: BackgroundTasks):
    if os.path.exists(LOCK_FILE) and (time.time() - os.path.getmtime(LOCK_FILE) < 600):
        raise HTTPException(status_code=429, detail="Audit déjà en cours.")
    
    background_tasks.add_task(run_terraform_scan_task)
    return {"status": "started", "message": "Scan AWS lancé en tâche de fond."}

@app.post("/api/scores")
async def receive_finops_score(data: dict):
    try:
        score_val = data.get('score', {}).get('global', 0)
        grade_val = data.get('score', {}).get('grade', 'N/A')
        query = "INSERT INTO finops_scores (score, grade, full_report, created_at) VALUES (%s, %s, %s, %s)"
        db_query(query, (score_val, grade_val, json.dumps(data), datetime.now()))
        return {"status": "success"}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/api/report")
def get_report():
    try:
        # 1. Récupération du score en DB
        db_score = db_query("SELECT score, grade FROM finops_scores ORDER BY created_at DESC LIMIT 1", fetchone=True)
        
        # Structure de score standardisée
        if db_score:
            current_score = {"global": db_score[0], "grade": db_score[1]}
        else:
            current_score = {"global": 0, "grade": "N/A"}

        # 2. Chargement des autres données
        raw_ec2 = read_json_safe("ec2.json")
        rds_data = read_json_safe("rds.json") or []
        prices = get_prices_from_db()

        # 3. Calcul rapide des coûts
        total_cost = 0
        if isinstance(raw_ec2, dict):
            for info in raw_ec2.values():
                i_type = info.get('type', 't3.micro')
                total_cost += float(prices.get(i_type, 0.01)) * 730

        # 4. LE PAYLOAD (Formaté pour ton Dashboard actuel)
        report_payload = {
            "score": current_score, # <--- C'est cette clé qui remplit le "0%"
            "total_cost": round(total_cost + (len(rds_data) * 12.0), 2),
            "last_scan": datetime.now().strftime("%H:%M"),
            "resources": {"ec2": raw_ec2, "rds": rds_data},
            "details": {
                "score": current_score # <--- Doublon de sécurité pour certains composants
            }
        }
        
        return report_payload

    except Exception as e:
        print(f"🔥 Erreur Dashboard : {e}")
        return {"score": {"global": 0}, "error": str(e)}

@app.get("/api/report/pdf")
def get_report_pdf(lang: str = Query("fr", enum=["fr", "en"])):
    try:
        pdf = generate_pdf(get_report(), lang)
        return Response(pdf, media_type="application/pdf", headers={"Content-Disposition": f'inline; filename="report-{lang}.pdf"'})
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
