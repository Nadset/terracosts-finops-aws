import requests

def test_full_process():
    print("🚀 Test du flux FinOps...")
    
    # 1. On vérifie que l'API est en ligne
    try:
        health = requests.get("http://localhost:8000/api/report")
        if health.status_code == 200:
            print("✅ API accessible et données JSON détectées.")
            score = health.json().get("score", 0)
            print(f"📊 Score actuel : {score}/100")
        else:
            print("❌ Erreur : Le scan n'a pas été généré (lance run.sh d'abord)")
            return
    except Exception as e:
        print(f"❌ API non joignable : {e}")
        return

    # 2. On déclenche l'envoi de l'email
    print("📧 Déclenchement de l'envoi de l'alerte email...")
    response = requests.post("http://localhost:8000/api/send-report")
    print(f"📩 Réponse SES : {response.json()}")

if __name__ == "__main__":
    test_full_process()
