output "kv_mount_path" {
  description = "Path of the KV v2 secrets engine."
  value       = vault_mount.kv.path
}

output "team_policies" {
  description = "Policy name per team."
  value       = { for name, policy in vault_policy.team : name => policy.name }
}

output "team_group_ids" {
  description = "Identity group ID per team."
  value       = { for name, group in vault_identity_group.team : name => group.id }
}

output "external_secrets_policy" {
  description = "Name of the read-only policy for the External Secrets Operator."
  value       = vault_policy.external_secrets.name
}

output "external_secrets_token" {
  description = "Generated read-only token for the External Secrets Operator."
  value       = try(vault_token.external_secrets[0].client_token, null)
  sensitive   = true
}
