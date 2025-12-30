#!/bin/bash
set -e

echo "🌍 Début pipeline FinOps AWS (lecture directe AWS)"

DATA_DIR="../data"

# ------------------------------
# 1️⃣ Récupérer EC2 et EBS
# ------------------------------
echo "📦 EC2 + EBS depuis AWS CLI"

aws ec2 describe-instances --query 'Reservations[].Instances[]' --output json > $DATA_DIR/ec2_raw.json
aws ec2 describe-volumes --query 'Volumes[]' --output json > $DATA_DIR/ebs_raw.json

# Transformer EC2 en objet {instanceId: {...}} pour compatibilité script
jq 'map({(.InstanceId): {az: .Placement.AvailabilityZone, state: .State.Name, type: .InstanceType, tags: (.Tags // {})}}) | add' \
   $DATA_DIR/ec2_raw.json > $DATA_DIR/ec2.json

jq '[.[] | .VolumeId]' $DATA_DIR/ebs_raw.json > $DATA_DIR/ebs.json

# ------------------------------
# 2️⃣ RDS
# ------------------------------
echo "📡 RDS depuis AWS CLI"
aws rds describe-db-instances --query 'DBInstances[]' --output json > $DATA_DIR/rds.json

# ------------------------------
# 3️⃣ Audit tags
# ------------------------------
echo "🏷️ Audit tags"
REQ_TAGS=("Owner" "CostCenter" "Environment")
REQ_TAGS_JSON=$(printf '%s\n' "${REQ_TAGS[@]}" | jq -R . | jq -s .)

# EC2 untagged
jq --argjson req "$REQ_TAGS_JSON" '[.[] | select(.tags==null or ([.tags | keys[]] | inside($req) | not))]' \
   $DATA_DIR/ec2.json > $DATA_DIR/ec2_untagged.json

# RDS untagged
jq --argjson req "$REQ_TAGS_JSON" '[.[] | select(.TagList==null or ([.TagList | keys[]] | inside($req) | not))]' \
   $DATA_DIR/rds.json > $DATA_DIR/rds_untagged.json

# ------------------------------
# 4️⃣ Détection gaspillages
# ------------------------------
echo "💤 Détection gaspillages"

jq '[.[] | select(.state != "running")]' $DATA_DIR/ec2.json > $DATA_DIR/ec2_stopped.json
jq '[.[] | select(.==null)]' $DATA_DIR/ebs.json > $DATA_DIR/ebs_orphan.json
jq '[.[] | select(.MultiAZ==true)]' $DATA_DIR/rds.json > $DATA_DIR/rds_multi_az.json

# ------------------------------
# 5️⃣ Score FinOps
# ------------------------------
echo "📊 Calcul score FinOps"

TOTAL_EC2=$(jq 'keys | length' $DATA_DIR/ec2.json)
STOPPED_EC2=$(jq 'length' $DATA_DIR/ec2_stopped.json)
UNTAGGED_EC2=$(jq 'length' $DATA_DIR/ec2_untagged.json)
TOTAL_RDS=$(jq 'length' $DATA_DIR/rds.json)
UNTAGGED_RDS=$(jq 'length' $DATA_DIR/rds_untagged.json)

# Protection division par zéro
EC2_DIV=$(( TOTAL_EC2 > 0 ? TOTAL_EC2 : 1 ))
RDS_DIV=$(( TOTAL_RDS > 0 ? TOTAL_RDS : 1 ))

SCORE=$((100 - (STOPPED_EC2*20/EC2_DIV) - (UNTAGGED_EC2*30/EC2_DIV) - (UNTAGGED_RDS*10/RDS_DIV)))

cat <<EOF > $DATA_DIR/score.json
{
  "total_ec2": $TOTAL_EC2,
  "stopped_ec2": $STOPPED_EC2,
  "untagged_ec2": $UNTAGGED_EC2,
  "total_rds": $TOTAL_RDS,
  "untagged_rds": $UNTAGGED_RDS,
  "finops_score": $SCORE
}
EOF

echo "✅ Pipeline FinOps terminé. Résultats dans $DATA_DIR/"
