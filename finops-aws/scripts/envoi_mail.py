#!/usr/bin/env python3
import json
import os
import sys

try:
    import requests
except ImportError:
    print("❌ Erreur: Le module 'requests' est manquant.")
    sys.exit(1)

def is_docker():
    return os.path.exists('/.dockerenv')

def send_report():
    # 1. Chemins et Hôtes
    if is_docker():
        score_file = "/app/data/final_score.json"
        backend_host = "backend"
    else:
        base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        score_file = os.path.join(base_dir, "data", "final_score.json")
        backend_host = "localhost"

    if not os.path.exists(score_file):
        print(f"❌ Erreur: Fichier {score_file} introuvable.")
        sys.exit(1)

    # 2. Lecture des données
    with open(score_file, 'r') as f:
        data = json.load(f)

    score_obj = data.get('score', {})
    score = score_obj.get('global', 0)
    grade = score_obj.get('grade', 'N/A')

    print(f"📩 Traitement du rapport FinOps (Score: {score}%, Grade: {grade})...")

    # 3. Payload pour le Dashboard
    payload = {
        "score": {"global": score, "grade": grade},
        "waste": data.get('sections', {}).get('waste', []),
        "tagging_issues": data.get('sections', {}).get('tagging', []),
        "summary": data.get('summary', {}),
        "timestamp": data.get('timestamp')
    }

    # 4. Envoi et Déclenchement
    base_url = f"http://{backend_host}:8000"
    
    try:
        # Étape A: Mise à jour du Dashboard
        print(f"🚀 Mise à jour du Dashboard sur {base_url}/api/scores...")
        resp_score = requests.post(f"{base_url}/api/scores", json=payload, timeout=10)

        if resp_score.status_code in [200, 201]:
            print(f"✅ Dashboard mis à jour ({score}%).")
            
            # Étape B: DÉCLENCHEMENT DE L'EMAIL (Le chaînon manquant !)
            print(f"📧 Déclenchement de l'envoi email via {base_url}/api/send-report...")
            resp_mail = requests.post(f"{base_url}/api/send-report", timeout=30)
            
            if resp_mail.status_code == 200:
                print(f"✅ Email envoyé avec succès ! Réponse : {resp_mail.json()}")
            else:
                print(f"⚠️ Dashboard mis à jour, mais l'envoi email a échoué : {resp_mail.text}")
        else:
            print(f"❌ Échec de mise à jour du Dashboard : {resp_score.status_code}")

    except Exception as e:
        print(f"❌ Erreur de communication avec le Backend : {e}")
        sys.exit(1)

if __name__ == "__main__":
    send_report()
