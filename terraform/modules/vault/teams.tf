locals {
  kv = vault_mount.kv.path

  team_paths = { for name, team in var.teams : name => coalesce(team.path, name) }
}

resource "vault_mount" "kv" {
  path        = var.kv_mount_path
  type        = "kv"
  options     = { version = "2" }
  description = "Doka Seca team secrets (KV v2)"
}

resource "vault_kv_secret_backend_v2" "kv" {
  mount        = vault_mount.kv.path
  max_versions = var.kv_max_versions
}

# Each team gets full CRUD on <mount>/<team-path>/* (see docs/security/secrets.md).
data "vault_policy_document" "team" {
  for_each = local.team_paths

  rule {
    path         = "${local.kv}/data/${each.value}/*"
    capabilities = ["create", "read", "update", "patch", "delete"]
    description  = "Manage secret versions"
  }

  rule {
    path         = "${local.kv}/metadata/${each.value}/*"
    capabilities = ["read", "list", "delete"]
    description  = "Browse and delete secrets"
  }

  rule {
    path         = "${local.kv}/subkeys/${each.value}/*"
    capabilities = ["read"]
    description  = "Read secret key names"
  }

  rule {
    path         = "${local.kv}/delete/${each.value}/*"
    capabilities = ["update"]
    description  = "Soft-delete secret versions"
  }

  rule {
    path         = "${local.kv}/undelete/${each.value}/*"
    capabilities = ["update"]
    description  = "Restore soft-deleted secret versions"
  }

  rule {
    path         = "${local.kv}/destroy/${each.value}/*"
    capabilities = ["update"]
    description  = "Permanently destroy secret versions"
  }

  rule {
    path         = "${local.kv}/metadata/"
    capabilities = ["list"]
    description  = "List top-level paths so the UI can navigate to the team folder"
  }
}

resource "vault_policy" "team" {
  for_each = local.team_paths

  name   = "${each.key}-policy"
  policy = data.vault_policy_document.team[each.key].hcl
}

# Teams are internal identity groups; membership (entities, OIDC/LDAP aliases) is managed outside this module.
resource "vault_identity_group" "team" {
  for_each = var.teams

  name     = each.key
  type     = "internal"
  policies = [vault_policy.team[each.key].name]

  external_member_entity_ids = true
  external_member_group_ids  = true

  metadata = {
    description = each.value.description
    path        = "${local.kv}/${local.team_paths[each.key]}"
    managed-by  = "terraform"
  }
}

# Read-only access used by the External Secrets Operator ClusterSecretStore.
data "vault_policy_document" "external_secrets" {
  rule {
    path         = "${local.kv}/data/*"
    capabilities = ["read"]
  }

  rule {
    path         = "${local.kv}/metadata/*"
    capabilities = ["read", "list"]
  }
}

resource "vault_policy" "external_secrets" {
  name   = "external-secrets-policy"
  policy = data.vault_policy_document.external_secrets.hcl
}

resource "vault_token" "external_secrets" {
  count = var.create_external_secrets_token ? 1 : 0

  display_name = "external-secrets"
  policies     = [vault_policy.external_secrets.name]
  # Orphan token: otherwise it is revoked together with the provider's short-lived child token.
  no_parent = true
  renewable = true
  ttl       = var.external_secrets_token_ttl

  renew_min_lease = 86400
  renew_increment = 2592000
}
