variable "tenant_id" {}
variable "subscription_id" {}
variable "github_owner" {}
variable "github_access_token" {}
variable "resource_group" {}
variable "aks_name" {}
variable "acr_name" {}
variable "acr_resource_group" {}
variable github_repos { type = list(string) }
variable "k8s_namespace" {}
variable "environment" {}