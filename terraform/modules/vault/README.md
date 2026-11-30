<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5 |
| <a name="requirement_kubernetes"></a> [kubernetes](#requirement\_kubernetes) | >= 2.0 |
| <a name="requirement_vault"></a> [vault](#requirement\_vault) | >= 4.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_kubernetes"></a> [kubernetes](#provider\_kubernetes) | >= 2.0 |
| <a name="provider_vault"></a> [vault](#provider\_vault) | >= 4.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [kubernetes_namespace.external_secrets](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/namespace) | resource |
| [kubernetes_secret.vault_token](https://registry.terraform.io/providers/hashicorp/kubernetes/latest/docs/resources/secret) | resource |
| [vault_identity_group.team](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/identity_group) | resource |
| [vault_kv_secret_backend_v2.kv](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/kv_secret_backend_v2) | resource |
| [vault_mount.kv](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/mount) | resource |
| [vault_policy.external_secrets](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/policy) | resource |
| [vault_policy.team](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/policy) | resource |
| [vault_token.external_secrets](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/resources/token) | resource |
| [vault_policy_document.external_secrets](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/data-sources/policy_document) | data source |
| [vault_policy_document.team](https://registry.terraform.io/providers/hashicorp/vault/latest/docs/data-sources/policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_create_external_secrets_token"></a> [create\_external\_secrets\_token](#input\_create\_external\_secrets\_token) | Whether to create an orphan, read-only token for the External Secrets Operator. | `bool` | `true` | no |
| <a name="input_external_secrets_token_ttl"></a> [external\_secrets\_token\_ttl](#input\_external\_secrets\_token\_ttl) | TTL of the generated External Secrets Operator token. | `string` | `"768h"` | no |
| <a name="input_kv_max_versions"></a> [kv\_max\_versions](#input\_kv\_max\_versions) | Number of versions kept per secret in the KV v2 engine. | `number` | `10` | no |
| <a name="input_kv_mount_path"></a> [kv\_mount\_path](#input\_kv\_mount\_path) | Path of the KV v2 secrets engine holding team secrets. | `string` | `"vault"` | no |
| <a name="input_manage_kubernetes_resources"></a> [manage\_kubernetes\_resources](#input\_manage\_kubernetes\_resources) | Whether to create the external-secrets namespace and Vault token secret in Kubernetes. Set to false to only configure Vault/OpenBao. | `bool` | `true` | no |
| <a name="input_teams"></a> [teams](#input\_teams) | Teams to create. Each team gets an identity group and a policy granting full access to <kv\_mount\_path>/<path>/*. path defaults to the team name. | <pre>map(object({<br/>    description = optional(string, "")<br/>    path        = optional(string)<br/>  }))</pre> | <pre>{<br/>  "platform": {<br/>    "description": "Platform team: S3, PostgreSQL and shared platform service credentials"<br/>  },<br/>  "team-a": {<br/>    "description": "Application team A"<br/>  },<br/>  "team-b": {<br/>    "description": "Application team B"<br/>  },<br/>  "team-c": {<br/>    "description": "Application team C"<br/>  }<br/>}</pre> | no |
| <a name="input_vault_token"></a> [vault\_token](#input\_vault\_token) | A Vault token to create in the external-secrets namespace for the External Secrets operator to use. If empty, the generated external-secrets token is used (when create\_external\_secrets\_token is true). | `string` | `""` | no |
| <a name="input_vault_token_secret_name"></a> [vault\_token\_secret\_name](#input\_vault\_token\_secret\_name) | Name of the Kubernetes secret to create for the Vault token. | `string` | `"vault-token"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_external_secrets_policy"></a> [external\_secrets\_policy](#output\_external\_secrets\_policy) | Name of the read-only policy for the External Secrets Operator. |
| <a name="output_external_secrets_token"></a> [external\_secrets\_token](#output\_external\_secrets\_token) | Generated read-only token for the External Secrets Operator. |
| <a name="output_kv_mount_path"></a> [kv\_mount\_path](#output\_kv\_mount\_path) | Path of the KV v2 secrets engine. |
| <a name="output_team_group_ids"></a> [team\_group\_ids](#output\_team\_group\_ids) | Identity group ID per team. |
| <a name="output_team_policies"></a> [team\_policies](#output\_team\_policies) | Policy name per team. |
<!-- END_TF_DOCS -->