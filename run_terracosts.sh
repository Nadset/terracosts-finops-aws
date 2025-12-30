#!/bin/bash
echo "--- Début du scan automatique $(date) ---"

# 1. Lancement du scan via l'API (on utilise l'URL interne du container pour plus de fiabilité)
docker exec terracosts-finops-backend curl -s -X POST http://localhost:8000/api/scan

# 2. Attente réelle (Terraform peut être lent selon le nombre de ressources)
echo "⏳ Attente de la fin du scan (60s)..."
sleep 60

# 3. Envoi de l'email
echo "📧 Envoi de l'email de rapport..."
docker exec terracosts-finops-backend python3 /app/scripts/envoi_mail.py

echo "--- Scan terminé avec succès le $(date) ---"
