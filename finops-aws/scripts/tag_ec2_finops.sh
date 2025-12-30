#!/bin/bash
set -euo pipefail

REGION="us-east-1"

TAGS=(
  "Key=FinOps,Value=true"
  "Key=Project,Value=StageTerraform"
  "Key=ExpiresAt,Value=2025-12-31"
  "Key=ManagedBy,Value=terracosts"
  "Key=BusinessUnit,Value=Finance"
)

echo "🔍 Récupération des EC2 dans la région $REGION ..."

EC2_IDS=$(aws ec2 describe-instances \
  --region "$REGION" \
  --query 'Reservations[].Instances[].InstanceId' \
  --output text)

if [[ -z "$EC2_IDS" ]]; then
  echo "⚠️ Aucun EC2 trouvé"
  exit 0
fi

echo "🖥️ EC2 trouvées : $EC2_IDS"
echo "🏷️ Application des tags FinOps..."

aws ec2 create-tags \
  --region "$REGION" \
  --resources $EC2_IDS \
  --tags "${TAGS[@]}"

echo "✅ Tags FinOps appliqués avec succès"

