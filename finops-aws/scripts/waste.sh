#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/../data"
RAW_JSON="$DATA_DIR/tf_outputs_raw.json"

echo "🔍 Analyse des gaspillages (Waste Detection)..."

TMP_FILE="$DATA_DIR/waste_details.tmp"
echo -n "" > "$TMP_FILE"

# 1. RDS GP2
jq -c '.rds_details.value | to_entries[] | 
    select(.value.storage_type == "gp2") | 
    {res: .key, type: "RDS", issue: "Stockage GP2 détecté (Migration GP3 conseillée)", impact: "-5%"}' \
    "$RAW_JSON" >> "$TMP_FILE" || true

# 2. EBS
jq -c '.ebs.value[] | 
    {res: ., type: "EBS", issue: "Volume persistant (Vérifier si orphelin)", impact: "-2%"}' \
    "$RAW_JSON" >> "$TMP_FILE" || true

# 3. RDS Public
jq -c '.rds_details.value | to_entries[] | 
    select(.value.publicly_accessible == true) | 
    {res: .key, type: "RDS", issue: "Accès public activé", impact: "-10%"}' \
    "$RAW_JSON" >> "$TMP_FILE" || true

# On transforme en tableau JSON
jq -s '.' "$TMP_FILE" > "$DATA_DIR/waste_details.json"
rm -f "$TMP_FILE"

echo "✅ Analyse Waste terminée."
