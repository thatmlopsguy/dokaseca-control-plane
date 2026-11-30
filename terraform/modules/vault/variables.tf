variable "vault_token_secret_name" {
  description = "Name of the Kubernetes secret to create for the Vault token."
  type        = string
  default     = "vault-token"
}

variable "vault_token" {
  description = "A Vault token to create in the external-secrets namespace for the External Secrets operator to use. If empty, the generated external-secrets token is used (when create_external_secrets_token is true)."
  type        = string
  sensitive   = true
  default     = ""
}

variable "manage_kubernetes_resources" {
  description = "Whether to create the external-secrets namespace and Vault token secret in Kubernetes. Set to false to only configure Vault/OpenBao."
  type        = bool
  default     = true
}

variable "kv_mount_path" {
  description = "Path of the KV v2 secrets engine holding team secrets."
  type        = string
  default     = "vault"
}

variable "kv_max_versions" {
  description = "Number of versions kept per secret in the KV v2 engine."
  type        = number
  default     = 10
}

variable "teams" {
  description = "Teams to create. Each team gets an identity group and a policy granting full access to <kv_mount_path>/<path>/*. path defaults to the team name."
  type = map(object({
    description = optional(string, "")
    path        = optional(string)
  }))
  default = {
    platform = { description = "Platform team: S3, PostgreSQL, Clickhouse and shared platform service credentials" }
    team-a   = { description = "Application team A" }
    team-b   = { description = "Application team B" }
    team-c   = { description = "Application team C" }
  }
}

variable "create_external_secrets_token" {
  description = "Whether to create an orphan, read-only token for the External Secrets Operator."
  type        = bool
  default     = true
}

variable "external_secrets_token_ttl" {
  description = "TTL of the generated External Secrets Operator token."
  type        = string
  default     = "768h"
}
