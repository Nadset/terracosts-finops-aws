#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA_DIR="$SCRIPT_DIR/../data"

echo "📊 Calcul du Score FinOps..."

# Vérification des fichiers
if [ ! -f "$DATA_DIR/waste_details.json" ] || [ ! -f "$DATA_DIR/tagging_details.json" ]; then
    echo "⚠️ Fichiers de détails manquants."
    exit 1
fi

# Calcul des pénalités (Correction de la syntaxe JQ)
WASTE_PENALTY=$(jq '[.[] | .impact | ltrimstr("-") | rtrimstr("%") | tonumber] | add // 0' "$DATA_DIR/waste_details.json")
TAG_PENALTY=$(jq '[.[] | .impact | ltrimstr("-") | rtrimstr("%") | tonumber] | add // 0' "$DATA_DIR/tagging_details.json")

GLOBAL_SCORE=$((100 - WASTE_PENALTY - TAG_PENALTY))
[ $GLOBAL_SCORE -lt 0 ] && GLOBAL_SCORE=0

# Attribution du Grade
if [ $GLOBAL_SCORE -ge 90 ]; then GRADE="A";
elif [ $GLOBAL_SCORE -ge 75 ]; then GRADE="B";
elif [ $GLOBAL_SCORE -ge 50 ]; then GRADE="C";
else GRADE="D"; fi

# Construction du JSON Final pour le Dashboard
# On utilise cat pour injecter directement les tableaux
jq -n \
  --argjson score_val "$GLOBAL_SCORE" \
  --arg grade_val "$GRADE" \
  --argjson waste_list "$(cat $DATA_DIR/waste_details.json)" \
  --argjson tag_list "$(cat $DATA_DIR/tagging_details.json)" \
  '{
    score: {
      global: $score_val,
      grade: $grade_val
    },
    sections: {
      waste: $waste_list,
      tagging: $tag_list
    }
  }' > "$DATA_DIR/final_score.json"

echo "✅ final_score.json généré (Score: $GLOBAL_SCORE%)"
