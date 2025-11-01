#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../terraform"
: "${TF_VAR_directory_password:?Set TF_VAR_directory_password}"
: "${TF_VAR_user_password:?Set TF_VAR_user_password}"
terraform init -upgrade
if grep -q 'workspaces_bundle *= *""' tfvars.example; then
  echo "WARNING: workspaces_bundle is empty. Run ./deploy/resolve_bundle_id.sh to discover a Windows 11 GPU bundle id for us-east-2, then update tfvars.example."
fi
terraform apply -auto-approve -var-file="tfvars.example"
