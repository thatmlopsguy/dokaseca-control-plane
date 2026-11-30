variable "environment" {
  description = "Name of the environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "stg", "prod"], lower(var.environment))
    error_message = "Invalid environment. Must be one of 'dev', 'stg' or 'prod'."
  }
}

variable "cloud_provider" {
  description = "Cloud provider to deploy infrastructure to"
  type        = string
  default     = "onprem"

  validation {
    condition     = contains(["onprem", "aws", "azure", "gcp"], lower(var.cloud_provider))
    error_message = "Invalid cloud provider. Must be one of 'onprem', 'aws', 'azure' or 'gcp'."
  }
}

variable "region" {
  description = "region of the kubernetes cluster"
  type        = string
  default     = "us-east"

  validation {
    condition     = contains(["eu-west", "apac", "us-east"], lower(var.region))
    error_message = "Invalid environment. Must be one of 'eu-west', 'apac' or 'us-east'."
  }
}

variable "cluster_name" {
  description = "Name of the Kubernetes cluster"
  type        = string
  default     = "standalone"
  validation {
    condition     = length(var.cluster_name) > 0
    error_message = "Cluster name must not be empty."
  }
}

variable "cluster_type" {
  description = "Type of the kubernetes cluster"
  type        = string
  default     = "stable"
  validation {
    condition     = contains(["stable", "canary"], lower(var.cluster_type))
    error_message = "Invalid cluster type. Must be one of 'stable' or 'canary'."
  }
}

variable "extra_mounts" {
  description = "Extra mounts for the cluster nodes as objects with host_path and container_path"
  type = list(object({
    host_path      = string
    container_path = string
  }))
  default = []
}

variable "domain_name" {
  description = "Domain name"
  type        = string
  default     = "dokaseca.local"
}

variable "enable_vault" {
  description = "Enable vault"
  type        = bool
  default     = false
}

variable "vault_address" {
  description = "Address of the Vault/OpenBao server configured by the vault module (8201 = OpenBao, 8200 = Vault in docker compose)"
  type        = string
  default     = "http://localhost:8201"
}

variable "vault_token" {
  description = "A Vault token to create in the external-secrets namespace for the External Secrets operator to use"
  default     = "root" # do not use in production, only for local development
  sensitive   = true
}

variable "kubernetes_distro" {
  description = "Name of the kubernetes distro"
  type        = string
  default     = "kind"

  validation {
    condition     = contains(["kind", "k3d", "k3s", "k0s", "vind"], lower(var.kubernetes_distro))
    error_message = "Invalid kubernetes distro. Must be one of 'kind', 'k3d', 'k3s', 'k0s' or 'vind'."
  }
}

variable "kubernetes_version" {
  description = "Version of the Kind node image"
  type        = string
  default     = "1.37.0"
}

variable "kubernetes_cni" {
  description = "Kubernetes CNI plugin to use"
  type        = string
  default     = "default"
  validation {
    condition     = contains(["default", "calico", "cilium", "flannel", "istio"], lower(var.kubernetes_cni))
    error_message = "Invalid kubernetes cni. Must be one of 'default', 'calico', 'cilium', 'flannel' or 'istio'."
  }
}

variable "kubernetes_cni_version" {
  description = "Version of the CNI plugin to use"
  type        = string
}

variable "enable_gateway_api" {
  description = "Enable or disable the Gateway API CRDs"
  type        = bool
  default     = false
}

variable "gateway_api_release_version" {
  description = "The version of the release to deploy"
  type        = string
  default     = "v1.4.1"

  validation {
    condition     = can(regex("^v?\\d+\\.\\d+\\.\\d+$", var.gateway_api_release_version))
    error_message = "The release version must be in the format 'vX.Y.Z' or 'X.Y.Z'"
  }
}

variable "gitops_controller" {
  description = "Gitops controller to use: argocd or fluxcd"
  type        = string
  default     = "argocd"
  validation {
    condition     = contains(["argocd", "fluxcd", "none"], lower(var.gitops_controller))
    error_message = "Invalid gitops controller. Must be one of 'argocd', 'fluxcd' or 'none'."
  }
}

variable "fluxcd_config" {
  description = "FluxCD configuration"
  type = object({
    namespace                     = string
    flux_version                  = string
    flux_registry                 = string
    cluster_type                  = string
    cluster_size                  = string
    git_token                     = string
    github_app_id                 = string
    github_app_installation_owner = string
    github_app_pem                = string
    git_url                       = string
    git_path                      = string
    git_ref                       = string
  })
  default = {
    namespace                     = "flux-system"
    flux_version                  = "2.x"
    flux_registry                 = "ghcr.io/fluxcd"
    cluster_type                  = "kubernetes"
    cluster_size                  = "medium"
    git_token                     = ""
    github_app_id                 = ""
    github_app_installation_owner = ""
    github_app_pem                = ""
    git_url                       = ""
    git_path                      = ""
    git_ref                       = ""
  }
}

variable "argocd_files_config" {
  type = object({
    load_addons    = bool
    load_workloads = bool
  })
  default = {
    load_addons    = true
    load_workloads = true
  }
}

variable "argocd_chart_version" {
  description = "Argocd helm chart version"
  type        = string
  default     = "7.8.2"
}

variable "teams" {
  description = "List of teams that can deploy workloads in the cluster"
  type        = map(string)
  default = {
    team-a = "true"
    team-b = "true"
    team-c = "false" # Example team, set to false to not deploy workloads
  }
}

variable "addon_ring" {
  description = "Addon ring to use for the cluster"
  type        = string
  default     = "dev"

  # Valid addon rings:
  # dev,
  # stg-aws, stg-azure, stg-gcp, stg-onprem,
  # prod-canary
  # prod-aws, prod-aws-canary, prod-aws-us-east, prod-aws-eu-west, prod-aws-apac
  # prod-azure, prod-azure-canary, prod-azure-us-east, prod-azure-eu-west, prod-azure-apac
  # prod-gcp, prod-gcp-canary, prod-gcp-us-east, prod-gcp-eu-west, prod-gcp-apac
  # prod-onprem, prod-onprem-canary, prod-onprem-us-east, prod-onprem-eu-west, prod-onprem-apac
  # see files: 'inventory/rings/{{metadata.labels.addon_ring}}.yaml' for the definition of each addon ring
}

variable "addons" {
  description = "Kubernetes addons"
  type        = any
  default = {
    # portal
    enable_backstage = false
    # dashboard
    enable_headlamp             = false
    enable_helm_dashboard       = false
    enable_komoplane            = false
    enable_dapr_dashboard       = false
    enable_kubernetes_dashboard = false
    enable_altinity_dashboard   = false
    enable_ocm_dashboard        = false
    # identity
    # delivery
    enable_argo_cd                 = true
    enable_argo_cd_image_updater   = true
    enable_gitops_promoter         = false
    enable_argo_rollouts           = true
    enable_argo_workflows          = true
    enable_argo_events             = false
    enable_kargo                   = false
    enable_keptn                   = false
    enable_cert_manager            = true
    enable_external_secrets        = true
    enable_velero                  = true
    enable_kube_prometheus_stack   = true
    enable_metrics_server          = true
    enable_keda                    = true
    enable_dapr                    = true
    enable_trivy                   = true
    enable_kro                     = false
    enable_kyverno                 = false
    enable_kyverno_policies        = false
    enable_kyverno_policy_reporter = false
    enable_capi_operator           = true # requires enable_cert_manager
    enable_cilium                  = false
    enable_calico                  = false
    enable_metallb                 = false
    enable_ingress_nginx           = true
    enable_ngrok                   = false
    enable_cilium                  = false
    enable_ray_operator            = false
    enable_opencost                = false
    enable_grafana_operator        = true
    enable_polaris                 = false
    enable_devlake                 = false
    # messaging
    enable_strimzi           = false
    enable_rabbitmq_operator = false
    enable_nats              = false
    enable_open_feature      = false
    enable_istio             = false
    enable_reloader          = false
    enable_karpor            = false
    enable_kubescape         = false
    enable_victoria_logs     = false
    # machine learning
    enable_mlflow           = false
    enable_kuberay          = false
    enable_seldon           = false
    enable_feast            = false
    enable_litellm          = false
    enable_litellm_operator = false
    # platform
    enable_teams = false
    # cloud provider specific
    # azure
    enable_azure_external_secrets = false
    # aws
    enable_aws_external_secrets = false
    # gcp
    enable_gcp_external_secrets = false
  }
}

# Addons Git
variable "gitops_org" {
  description = "Git repository org/user contains for addons"
  type        = string
  default     = "https://github.com/thatmlopsguy"
}

variable "gitops_addons_repo" {
  description = "Git repository contains for addons"
  type        = string
  default     = "dokaseca-addons"
}

variable "gitops_addons_revision" {
  description = "Git repository revision/branch/ref for addons"
  type        = string
  default     = "main"
}

variable "gitops_addons_basepath" {
  description = "Git repository base path for addons"
  type        = string
  default     = "gitops"
}

variable "gitops_addons_path" {
  description = "Git repository path for addons"
  type        = string
  default     = "addons"
}

# Addons Extra Git
variable "gitops_addons_extras_repo" {
  description = "Git repository contains for addon resources"
  type        = string
  default     = "helm-charts"
}

variable "gitops_addons_extras_basepath" {
  description = "Git repository base path for addon resources"
  type        = string
  default     = "charts"
}

variable "gitops_addons_extras_revision" {
  description = "Git repository revision/branch/ref for addon resources"
  type        = string
  default     = "main"
}

# Workloads Git
variable "gitops_workloads_repo" {
  description = "Git repository contains for workload"
  type        = string
  default     = "gitops-bridge"
}

variable "gitops_workloads_basepath" {
  description = "Git repository base path for workload"
  type        = string
  default     = "dokaseca-workloads"
}

variable "gitops_workloads_path" {
  description = "Git repository path for workload"
  type        = string
  default     = "argocd/workloads"
}

variable "gitops_workloads_revision" {
  description = "Git repository revision/branch/ref for workload"
  type        = string
  default     = "main"
}
