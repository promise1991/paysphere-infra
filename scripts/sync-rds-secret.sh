#!/usr/bin/env bash
# Run after terraform apply, before CD deploy.
# Builds DATABASE_URL from the RDS-managed master secret and merges it
# into paysphere/production without printing any secret value.
set -euo pipefail
export AWS_PROFILE="${AWS_PROFILE:-swiftbite-new}" AWS_REGION=eu-north-1
ENDPOINT=$(terraform output -raw rds_endpoint)
MASTER_ARN=$(terraform output -raw rds_master_secret_arn)
MASTER=$(aws secretsmanager get-secret-value --secret-id "$MASTER_ARN" --query SecretString --output text)
CURRENT=$(aws secretsmanager get-secret-value --secret-id paysphere/production --query SecretString --output text)
UPDATED=$(MASTER="$MASTER" CURRENT="$CURRENT" ENDPOINT="$ENDPOINT" python3 - << 'PY'
import json, os, urllib.parse
master = json.loads(os.environ["MASTER"])
current = json.loads(os.environ["CURRENT"])
password = urllib.parse.quote(master["password"], safe="")
current["DATABASE_URL"] = f"postgresql://paysphere:{password}@{os.environ['ENDPOINT']}:5432/paysphere"
print(json.dumps(current))
PY
)
aws secretsmanager put-secret-value --secret-id paysphere/production --secret-string "$UPDATED" >/dev/null
echo "DATABASE_URL synced to RDS endpoint (value not printed)"
