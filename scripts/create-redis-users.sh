#!/usr/bin/env bash
# Create dedicated ACL users for platform services on Redis and/or Valkey.
# Usage: ./scripts/create-redis-users.sh [redis|valkey|all]   (default: redis)
#
# The engine can also be selected with CACHE_ENGINE=redis|valkey|all.
# Variables below use the REDIS_ prefix for Redis and the VALKEY_ prefix for Valkey.
#
# Optional environment variables (<P> = REDIS or VALKEY):
#   <P>_CONTAINER          Container name (default: redis / valkey)
#   <P>_ADMIN_USER         Admin user for ACL commands (default: default)
#   <P>_PASSWORD           Admin password (auto-detected from container env if unset)
#
# Service credential overrides (default: <service>_user / <service>_password):
#   <P>_LANGFUSE_USER / <P>_LANGFUSE_PASSWORD
#   <P>_LITELLM_USER / <P>_LITELLM_PASSWORD
#   <P>_AIRFLOW_USER / <P>_AIRFLOW_PASSWORD
#   <P>_DAGSTER_USER / <P>_DAGSTER_PASSWORD
#   <P>_SUPERSET_USER / <P>_SUPERSET_PASSWORD
#   <P>_HARBOR_USER / <P>_HARBOR_PASSWORD
#   <P>_UPTRACE_USER / <P>_UPTRACE_PASSWORD
#   <P>_FEAST_USER / <P>_FEAST_PASSWORD
#   <P>_FALCOSIDEKICK_USER / <P>_FALCOSIDEKICK_PASSWORD
#   <P>_GITEA_USER / <P>_GITEA_PASSWORD
#   <P>_FORGEJO_USER / <P>_FORGEJO_PASSWORD
#   <P>_AUTHELIA_USER / <P>_AUTHELIA_PASSWORD
#   <P>_ONEUPTIME_USER / <P>_ONEUPTIME_PASSWORD
#   <P>_ATLANTIS_USER / <P>_ATLANTIS_PASSWORD
#   <P>_DAPR_USER / <P>_DAPR_PASSWORD
#   <P>_PORTKEY_USER / <P>_PORTKEY_PASSWORD
set -euo pipefail

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load common functions
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

# Format: service:ENV_SUFFIX
SERVICES=(
  langfuse:LANGFUSE
  litellm:LITELLM
  airflow:AIRFLOW
  dagster:DAGSTER
  superset:SUPERSET
  harbor:HARBOR
  uptrace:UPTRACE
  feast:FEAST
  falcosidekick:FALCOSIDEKICK
  gitea:GITEA
  forgejo:FORGEJO
  authelia:AUTHELIA
  oneuptime:ONEUPTIME
  atlantis:ATLANTIS
  dapr:DAPR
  portkey:PORTKEY
)

# Set per engine by configure_engine.
ENGINE=""
ENV_PREFIX=""
CONTAINER=""
ADMIN_USER=""
ADMIN_PASSWORD=""
CLI=""

usage() {
  echo "Usage: $0 [redis|valkey|all]"
}

# Read an engine-scoped variable, e.g. env_or VALKEY CONTAINER valkey -> ${VALKEY_CONTAINER:-valkey}
env_or() {
  local var="$1_$2"
  printf '%s' "${!var:-$3}"
}

configure_engine() {
  ENGINE="$1"
  ENV_PREFIX="${ENGINE^^}"
  CONTAINER="$(env_or "${ENV_PREFIX}" CONTAINER "${ENGINE}")"
  ADMIN_USER="$(env_or "${ENV_PREFIX}" ADMIN_USER default)"
  ADMIN_PASSWORD="$(env_or "${ENV_PREFIX}" PASSWORD "")"
  CLI=""
}

cli_exec() {
  if [[ -n "${ADMIN_PASSWORD}" ]]; then
    docker exec "${CONTAINER}" "${CLI}" --no-auth-warning --user "${ADMIN_USER}" -a "${ADMIN_PASSWORD}" "$@"
  else
    docker exec "${CONTAINER}" "${CLI}" --user "${ADMIN_USER}" "$@"
  fi
}

check_prerequisites() {
  if ! command -v docker > /dev/null 2>&1; then
    print_error "docker is required but not installed."
    exit 1
  fi
}

check_container() {
  if ! docker inspect --format='{{.State.Running}}' "${CONTAINER}" 2> /dev/null | grep -q true; then
    print_error "Container '${CONTAINER}' is not running."
    return 1
  fi
}

# Prefer the engine's native CLI; Valkey images may also ship redis-cli as a compat alias.
detect_cli() {
  local candidates=(redis-cli valkey-cli)
  [[ "${ENGINE}" == "valkey" ]] && candidates=(valkey-cli redis-cli)

  local candidate
  for candidate in "${candidates[@]}"; do
    if docker exec "${CONTAINER}" sh -c "command -v ${candidate}" > /dev/null 2>&1; then
      CLI="${candidate}"
      return 0
    fi
  done

  print_error "Neither redis-cli nor valkey-cli found in container '${CONTAINER}'."
  return 1
}

autodetect_admin_password() {
  if [[ -n "${ADMIN_PASSWORD}" ]]; then
    return
  fi

  ADMIN_PASSWORD=$(docker inspect --format='{{range .Config.Env}}{{println .}}{{end}}' "${CONTAINER}" |
    awk -F= -v key="${ENV_PREFIX}_PASSWORD" '$1==key {sub(/^[^=]*=/, ""); print}' |
    tail -n1)
}

create_users() {
  configure_engine "$1"
  print_header "Creating ${ENGINE} ACL users (container: ${CONTAINER})"

  check_container || return 1
  detect_cli || return 1
  autodetect_admin_password

  if [[ -n "${ADMIN_PASSWORD}" ]]; then
    print_info "Using password authentication for ${ENGINE} admin user '${ADMIN_USER}' via ${CLI}."
  else
    print_info "${ENV_PREFIX}_PASSWORD is unset; trying passwordless auth for ${ENGINE} admin user '${ADMIN_USER}'."
  fi

  # Validate we can connect before applying ACL changes.
  if [[ "$(cli_exec PING 2>&1)" != "PONG" ]]; then
    print_error "Unable to authenticate to ${ENGINE} as '${ADMIN_USER}'. Set ${ENV_PREFIX}_PASSWORD."
    return 1
  fi

  printf '\n%-14s %-24s %s\n' "SERVICE" "USERNAME" "PASSWORD"
  printf '%-14s %-24s %s\n' "-------" "--------" "--------"

  local entry service suffix username password
  for entry in "${SERVICES[@]}"; do
    service="${entry%%:*}"
    suffix="${entry##*:}"

    username="$(env_or "${ENV_PREFIX}" "${suffix}_USER" "${service}_user")"
    password="$(env_or "${ENV_PREFIX}" "${suffix}_PASSWORD" "${service}_password")"

    # resetpass makes re-runs rotate the password instead of adding another one;
    # &* is required for pub/sub (Celery, Langfuse, Dapr) since acl-pubsub-default is resetchannels.
    if ! cli_exec ACL SETUSER "${username}" on resetpass ">${password}" "~*" "&*" "+@all" > /dev/null; then
      print_error "Failed to create ${ENGINE} user '${username}'."
      return 1
    fi
    printf '%-14s %-24s %s\n' "${service}" "${username}" "${password}"
  done

  print_success "Done (${ENGINE})."
}

main() {
  local target="${1:-${CACHE_ENGINE:-redis}}"
  local engines

  case "${target}" in
    redis | valkey) engines=("${target}") ;;
    all) engines=(redis valkey) ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 1
      ;;
  esac

  check_prerequisites

  local engine failed=0
  for engine in "${engines[@]}"; do
    create_users "${engine}" || failed=1
  done

  exit "${failed}"
}

main "$@"
