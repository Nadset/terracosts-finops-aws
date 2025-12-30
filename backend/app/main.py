import os
import json
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

# 1. Initialisation de l'app
app = FastAPI()

# 2. Configuration CORS (Indispensable pour React)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# 3. Chemin du fichier (Vérifie bien que le volume est monté dans Docker)
DATA_FILE = "/app/data/score.json"

# 4. Définition de la route (Note bien le /api/score)
@app.get("/api/score")
async def get_score():
    if not os.path.exists(DATA_FILE):
        return {"global": 0, "grade": "N/A", "message": "Fichier JSON introuvable sur le volume"}
    
    try:
        with open(DATA_FILE, "r") as f:
            data = json.load(f)
            return data
    except Exception as e:
        return {"error": str(e)}

# 5. Route de secours pour tester le fonctionnement global
@app.get("/")
async def read_root():
    return {"status": "FastAPI is running"}
