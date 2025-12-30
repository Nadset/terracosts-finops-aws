#!/bin/bash
set -e

# Dossier Terraform
TF_DIR="terraform"

# Vérifie qu'on est dans le bon dossier
if [ ! -d "$TF_DIR" ]; then
  echo "❌ Dossier $TF_DIR introuvable"
  exit 1
fi

cd $TF_DIR

# Initialise Terraform (télécharge providers si nécessaire)
terraform init -upgrade

# Applique Terraform pour remplir l'état (lecture seule ici)
terraform apply -auto-approve

# Vérifie si l'output 'ec2' existe
OUTPUTS=$(terraform output -json || echo "{}")

if echo "$OUTPUTS" | jq -e '.ec2' >/dev/null; then
  echo "✅ Output EC2 trouvé :"
  terraform output -json ec2 | jq
else
  echo "⚠️ Aucun output EC2 trouvé. Vérifie que tu as des instances dans la région et les permissions API."
fi
