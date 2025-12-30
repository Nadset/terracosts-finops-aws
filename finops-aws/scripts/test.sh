#!/bin/bash

set -euo pipefail

# Définition des dossiers
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/../data"
TF_DIR="$SCRIPT_DIR/../terraform"

mkdir -p "$DATA_DIR"

echo "------------------------------------------"
echo "📦 [1/6] Terraform : Provisioning / Refresh"
echo "------------------------------------------"
cd "$TF_DIR"
terraform init -upgrade
terraform apply -auto-approve

# Export des outputs
terraform output -json > "$DATA_DIR/tf_outputs_raw.json"

echo "------------------------------------------"
echo "📥 [2/6] Extraction et Nettoyage des données"
echo "------------------------------------------"

cat "$DATA_DIR/tf_outputs_raw.json" | jq '.ec2.value // {}' > "$DATA_DIR/ec2.json"
#cat "$DATA_DIR/tf_outputs_raw.json" | jq '.ebs.value // []' > "$DATA_DIR/ebs.json"
cat "$DATA_DIR/tf_outputs_raw.json" | jq '.rds.value // []' > "$DATA_DIR/rds.json"

echo "✅ Données extraites dans $DATA_DIR"

echo "------------------------------------------"
echo "🏷️ [3/6] Audit Tagging"
echo "------------------------------------------"
cd "$SCRIPT_DIR"
./tagging.sh

echo "------------------------------------------"
echo "💤 [4/6] Détection Gaspillages (Waste)"
echo "------------------------------------------"
./waste.sh

echo "------------------------------------------"
echo "📊 [5/6] Calcul Score FinOps"
echo "------------------------------------------"
./score.sh

echo "------------------------------------------"
echo "🚀 [6/6] Synchronisation Dashboard & Notifications"
echo "------------------------------------------"
# Utilisation du chemin absolu calculé dynamiquement pour Python
python3 "${SCRIPT_DIR}/envoi_mail.py"

# ==========================================
# ✅ NETTOYAGE FINAL
# ==========================================
echo "🧹 Nettoyage des fichiers temporaires..."
# On ne supprime que si l'envoi a réussi (grâce à set -e)
rm -f "$DATA_DIR/tf_outputs_raw.json"

echo "=========================================="
echo "✅ FinOps AWS complet pour TerraCosts"
echo "=========================================="
