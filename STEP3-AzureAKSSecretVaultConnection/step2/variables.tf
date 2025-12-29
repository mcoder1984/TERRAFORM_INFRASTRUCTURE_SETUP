variable "tenant_id" {}
variable "subscription_id" {}
variable "aks_resource_group" {}
variable "aks_name" {}
variable "namespace" {}

variable "vault_name" {}

variable "secrets" {
  type = list(object({
    objectName = string
    objectType = string
  }))
  description = "List of secrets to pull from Key Vault (used in 'objects' field)"
}

variable "secret_objects" {
  # description = "List of Kubernetes secretObjects mapping KV secrets to K8s secrets"
  type = list(object({
    key = string
    objectName = string
  }))
}
