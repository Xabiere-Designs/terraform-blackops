#!/usr/bin/env bash
set -euo pipefail

export AWS_ACCESS_KEY_ID="${AWS_ACCESS_KEY_ID:-test}"
export AWS_SECRET_ACCESS_KEY="${AWS_SECRET_ACCESS_KEY:-test}"
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-us-east-1}"
ENDPOINT="${ENDPOINT:-http://localhost:4566}"

# Preflight: LocalStack reachable
if ! curl -fsS "$ENDPOINT/_localstack/health" >/dev/null; then
  echo "LocalStack not reachable at $ENDPOINT"
  echo "   Start it from repo root: make up"
  exit 1
fi

echo "Running Terraform checks..."
terraform fmt -check -recursive
terraform validate

terraform init -input=false >/dev/null
terraform apply -auto-approve

echo "Verifying S3 buckets exist..."
aws --endpoint-url="$ENDPOINT" s3api head-bucket --bucket candidate-challenge-input >/dev/null
aws --endpoint-url="$ENDPOINT" s3api head-bucket --bucket candidate-challenge-output >/dev/null
aws --endpoint-url="$ENDPOINT" s3api head-bucket --bucket candidate-challenge-manual-review >/dev/null

echo "Verifying lifecycle rules..."
# input lifecycle: 30 STANDARD_IA, 90 ONEZONE_IA
aws --endpoint-url="$ENDPOINT" s3api get-bucket-lifecycle-configuration \
  --bucket candidate-challenge-input >/tmp/input_lc.json
grep -q '"StorageClass": "STANDARD_IA"' /tmp/input_lc.json
grep -q '"Days": 30' /tmp/input_lc.json
grep -q '"StorageClass": "ONEZONE_IA"' /tmp/input_lc.json
grep -q '"Days": 90' /tmp/input_lc.json

# output lifecycle: INTELLIGENT_TIERING
aws --endpoint-url="$ENDPOINT" s3api get-bucket-lifecycle-configuration \
  --bucket candidate-challenge-output >/tmp/output_lc.json
grep -q '"StorageClass": "INTELLIGENT_TIERING"' /tmp/output_lc.json

echo "Verifying versioning enabled..."
aws --endpoint-url="$ENDPOINT" s3api get-bucket-versioning \
  --bucket candidate-challenge-manual-review >/tmp/versioning.json
grep -q '"Status": "Enabled"' /tmp/versioning.json

ROLE_ARN="$(terraform output -raw app_role_arn)"
echo "app_role_arn=$ROLE_ARN"

echo "Verifying IAM role exists..."
aws --endpoint-url="$ENDPOINT" iam get-role --role-name candidate-challenge-app-role >/tmp/role.json

echo "Verifying IRSA trust policy includes correct sub/aud..."
grep -q 'sts:AssumeRoleWithWebIdentity' /tmp/role.json
grep -q 'system:serviceaccount:candidate-challenge:candidate-challenge-app' /tmp/role.json
grep -q 'sts.amazonaws.com' /tmp/role.json

echo "infra tests passed"

# Optional cleanup
if [[ "${CLEANUP:-0}" == "1" ]]; then
  echo "CLEANUP=1 set, destroying resources..."
  terraform destroy -auto-approve
fi