variable "tenant_id" {}
variable "subscription_id" {}
variable "github_owner" {}
variable "github_access_token" {}
variable "resource_group" {}
variable "aks_name" {}
variable "acr_name" {}
variable "acr_resource_group" {}
variable github_repos { type = list(string) }
variable "container_port" {}
variable "target_port" {}
variable "k8s_namespace" {}
variable "environment" {}


variable "secrets" {
  type = list(object({
    name = string
    secret_name = string
    key = string
  }))
  description = "List of secrets to pull from Key Vault (used in 'objects' field)"
}
variable "env_vars" {
  type = list(object({
    key = string
    value = string
  }))
}
