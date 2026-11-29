variable "environment" {
  description = "Name of the environment"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "stg", "prod"], lower(var.environment))
    error_message = "Invalid environment. Must be one of 'dev', 'stg' or 'prod'."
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

variable "cloud_provider" {
  description = "Cloud provider to deploy infrastructure to"
  type        = string
  default     = "onprem"

  validation {
    condition     = contains(["onprem", "aws", "azure", "gcp"], lower(var.cloud_provider))
    error_message = "Invalid cloud provider. Must be one of 'onprem', 'aws', 'azure' or 'gcp'."
  }
}

variable "create" {
  description = "Create terraform resources"
  type        = bool
  default     = true
}

variable "argocd" {
  description = "argocd helm options"
  type        = any
  default     = {}
}

variable "install" {
  description = "Deploy argocd helm"
  type        = bool
  default     = true
}

variable "cluster" {
  description = "argocd cluster secret"
  type        = any
  default     = null
}

variable "apps" {
  description = "argocd app of apps to deploy"
  type        = any
  default     = {}
}
