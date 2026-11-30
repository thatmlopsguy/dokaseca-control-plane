#!/usr/bin/env bash
set -euo pipefail

# Create each bucket (if missing) and a dedicated RustFS user per bucket with a read/write
# policy scoped to that bucket.
# Credentials are loaded from .env via direnv (see .envrc).
# Requires: rc (RustFS CLI) -- https://github.com/rustfs/cli
#
# Usage:
#   ./scripts/rustfs-create-users.sh
#
# Environment variables (all optional):
#   RUSTFS_ENDPOINT      RustFS S3 endpoint     (default: http://localhost:9080)
#   RUSTFS_ACCESS_KEY    RustFS admin access key (default: rustfsadmin)
#   RUSTFS_SECRET_KEY    RustFS admin secret key (default: rustfssecret)
#   RC_ALIAS             rc alias name          (default: local)

RUSTFS_ENDPOINT="${RUSTFS_ENDPOINT:-http://localhost:9080}"
RUSTFS_ACCESS_KEY="${RUSTFS_ACCESS_KEY:-rustfsadmin}"
RUSTFS_SECRET_KEY="${RUSTFS_SECRET_KEY:-rustfssecret}"
RC_ALIAS="${RC_ALIAS:-local}"

# Buckets and their corresponding .env variable prefixes
# Format: bucket_name:ENV_PREFIX
BUCKETS=(
  velero:RUSTFS_VELERO
  loki:RUSTFS_LOKI
  tempo:RUSTFS_TEMPO
  victoriametrics:RUSTFS_VICTORIA_METRICS
  victoriatraces:RUSTFS_VICTORIA_TRACES
  victorialogs:RUSTFS_VICTORIA_LOGS
  reportportal:RUSTFS_REPORT_PORTAL
  mlflow:RUSTFS_MLFLOW
  langfuse:RUSTFS_LANGFUSE
  pyroscope:RUSTFS_PYROSCOPE
  harbor:RUSTFS_HARBOR
  chartmuseum:RUSTFS_CHARTMUSEUM
  falcosidekick:RUSTFS_FALCOSIDEKICK
  argoworkflows:RUSTFS_ARGO_WORKFLOWS
  thanos:RUSTFS_THANOS
  mimir:RUSTFS_MIMIR
  cortex:RUSTFS_CORTEX
  milvus:RUSTFS_MILVUS
  airflow:RUSTFS_AIRFLOW
  opensearch:RUSTFS_OPENSEARCH
  parca:RUSTFS_PARCA
)

# ---------- helpers ----------------------------------------------------------

info() { printf '[INFO]  %s\n' "$1"; }
error() { printf '[ERROR] %s\n' "$1" >&2; }

check_prerequisites() {
  if ! command -v rc &> /dev/null; then
    error "rc (RustFS CLI) is not installed. Install it from https://github.com/rustfs/cli"
    exit 1
  fi
}

create_bucket_policy() {
  local bucket="$1"
  local policy_name="$2"

  local policy_json
  policy_json=$(
    cat << EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:GetObject",
        "s3:PutObject",
        "s3:DeleteObject",
        "s3:ListBucket",
        "s3:GetBucketLocation"
      ],
      "Resource": [
        "arn:aws:s3:::${bucket}",
        "arn:aws:s3:::${bucket}/*"
      ]
    }
  ]
}
EOF
  )

  local tmp_file
  tmp_file=$(mktemp)
  printf '%s' "${policy_json}" > "${tmp_file}"
  rc admin policy create "${RC_ALIAS}" "${policy_name}" "${tmp_file}"
  rm -f "${tmp_file}"
}

# ---------- main -------------------------------------------------------------

check_prerequisites

info "Configuring rc alias '${RC_ALIAS}' -> ${RUSTFS_ENDPOINT}"
rc alias set "${RC_ALIAS}" "${RUSTFS_ENDPOINT}" "${RUSTFS_ACCESS_KEY}" "${RUSTFS_SECRET_KEY}"

printf '\n%-20s %-20s %s\n' "BUCKET" "USERNAME" "PASSWORD"
printf '%-20s %-20s %s\n' "------" "--------" "--------"

for entry in "${BUCKETS[@]}"; do
  bucket="${entry%%:*}"
  env_prefix="${entry##*:}"

  user_var="${env_prefix}_USER"
  pass_var="${env_prefix}_PASSWORD"
  username="${!user_var:-}"
  password="${!pass_var:-}"

  if [[ -z "${username}" || -z "${password}" ]]; then
    error "Missing ${user_var} or ${pass_var} in .env -- skipping bucket '${bucket}'"
    continue
  fi

  policy_name="${username}_policy"

  rc bucket create "${RC_ALIAS}/${bucket}" --ignore-existing

  # Create (or update) the policy scoped to this bucket
  create_bucket_policy "${bucket}" "${policy_name}"

  # Create (or update) the user
  if rc admin user info "${RC_ALIAS}" "${username}" &> /dev/null; then
    info "User '${username}' already exists -- updating"
  fi
  rc admin user add "${RC_ALIAS}" "${username}" "${password}"

  # Attach the policy to the user
  rc admin policy attach "${RC_ALIAS}" "${policy_name}" --user "${username}"

  printf '%-20s %-20s %s\n' "${bucket}" "${username}" "${password}"
done

printf '\nDone.\n'
