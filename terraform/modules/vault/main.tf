locals {
  has_vault_token = nonsensitive(var.vault_token != "")
  eso_token       = local.has_vault_token ? var.vault_token : try(vault_token.external_secrets[0].client_token, "")
}

moved {
  from = kubernetes_namespace.external_secrets
  to   = kubernetes_namespace.external_secrets[0]
}

resource "kubernetes_namespace" "external_secrets" {
  count = var.manage_kubernetes_resources ? 1 : 0

  metadata {
    name = "external-secrets"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# Create a Kubernetes secret containing a Vault token for the External Secrets controller.
resource "kubernetes_secret" "vault_token" {
  count = var.manage_kubernetes_resources && (local.has_vault_token || var.create_external_secrets_token) ? 1 : 0

  metadata {
    name      = var.vault_token_secret_name
    namespace = "external-secrets"
  }

  data = {
    token = local.eso_token
  }

  type = "Opaque"

  lifecycle {
    ignore_changes = [metadata]
  }

  depends_on = [kubernetes_namespace.external_secrets]
}
