#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/../data"
RAW_JSON="$DATA_DIR/tf_outputs_raw.json"

echo "🏷️ Analyse de la Gouvernance (Tagging Compliance)..."

# Initialisation d'un fichier temporaire vide
TMP_FILE="$DATA_DIR/tagging_details.tmp"
echo -n "" > "$TMP_FILE"

if [ ! -f "$RAW_JSON" ]; then
    echo "⚠️ Erreur : $RAW_JSON introuvable."
    exit 1
fi

# Extraction des instances EC2 mal tagguées (on génère des objets JSON bruts)
jq -c '.ec2.value | to_entries[] | 
    select(.value.tags.Environment == null or .value.tags.Owner == null) | 
    {
        res: .key, 
        type: "EC2", 
        issue: ("Tags manquants: " + (if .value.tags.Environment == null then "Environment " else "" end) + (if .value.tags.Owner == null then "Owner" else "" end)), 
        impact: "-5%"
    }' "$RAW_JSON" >> "$TMP_FILE" || true

# On transforme la liste d'objets en un vrai tableau JSON [{},{}]
jq -s '.' "$TMP_FILE" > "$DATA_DIR/tagging_details.json"
rm -f "$TMP_FILE"

echo "✅ Analyse Tagging terminée."
