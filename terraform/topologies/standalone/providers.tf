terraform {
  required_providers {
    kind = {
      source  = "tehcyx/kind"
      version = "0.13.0"
    }

    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.15"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "2.38.0"
    }

    kubectl = {
      source  = "gavinbunney/kubectl"
      version = "1.19.0"
    }

    vault = {
      source  = "hashicorp/vault"
      version = "5.5.0"
    }

    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "kind" {
}

provider "kubernetes" {
  config_path = fileexists(local.kubeconfig_path) ? local.kubeconfig_path : null
}

provider "helm" {
  kubernetes {
    config_path = fileexists(local.kubeconfig_path) ? local.kubeconfig_path : null
  }
}

provider "kubectl" {
  config_path      = fileexists(local.kubeconfig_path) ? local.kubeconfig_path : null
  load_config_file = fileexists(local.kubeconfig_path)
}

provider "vault" {
  # Defaults to the OpenBao container from docker/compose/secrets.compose.yml.
  # The admin token is read from the VAULT_TOKEN environment variable
  # (e.g. `export VAULT_TOKEN=root` for the dev server).
  address = var.vault_address
  # If you are using Vault with TLS, you may also need to
  # specify the CA certificate or disable TLS verification.
  # ca_cert = "/path/to/ca.pem"
  # skip_tls_verify = true
  # If you are using Vault with a specific namespace,
  # you can specify it here.
  # namespace = "your-namespace"
  # If you are using Vault with a specific auth method,
  # you can specify it here.
  # auth_method = "your-auth-method"
}
