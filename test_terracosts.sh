#!/bin/bash
set -e

echo "🔹 Test SaaS Terracosts FinOps"

# Vérifier si docker-compose.yml existe
if [ ! -f docker-compose.yml ]; then
    echo "❌ Erreur : docker-compose.yml introuvable. Placez-vous dans le bon répertoire."
    exit 1
fi

echo "1️⃣ Lister les containers Docker"
docker compose ps || true
echo

# Récupérer les noms des containers backend et frontend
BACKEND=$(docker compose ps -q backend)
FRONTEND=$(docker compose ps -q frontend)

if [ -z "$BACKEND" ] || [ -z "$FRONTEND" ]; then
    echo "❌ Containers backend ou frontend non trouvés. Démarrez-les avec 'docker compose up -d'."
    exit 1
fi

echo "2️⃣ Tester le backend directement (via container)"
docker exec "$BACKEND" sh -c "apt update -qq && apt install -y curl > /dev/null 2>&1 && curl -s http://localhost:8000/api/score" || echo "⚠️ Impossible de tester backend"
echo
echo "3️⃣ Tester via Nginx (proxy SaaS)"
curl -s http://localhost/api/score || echo "⚠️ Impossible de joindre Nginx"
echo
echo "4️⃣ Tester frontend React"
FRONTEND_URL="http://localhost:5173"
if curl -s --head --request GET "$FRONTEND_URL" | grep "200 OK" > /dev/null; then
    echo "✅ Frontend React accessible sur $FRONTEND_URL"
else
    echo "⚠️ Frontend React non accessible sur $FRONTEND_URL"
fi
echo
echo "🔹 Test terminé !"

