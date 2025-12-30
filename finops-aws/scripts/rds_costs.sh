#!/bin/bash
set -e

# Exemples fictifs de récupération RDS et coûts depuis ton API
# Remplace les commandes curl par ton endpoint réel

API_TOKEN=$1
mkdir -p data

echo "📡 Récupération RDS"
curl -s -H "Authorization: Bearer $API_TOKEN" "https://mon-api.example.com/rds" > data/rds.json

echo "💰 Récupération Coûts"
curl -s -H "Authorization: Bearer $API_TOKEN" "https://mon-api.example.com/costs" > data/costs.json
