variable "tenant_id" {}
variable "subscription_id" {}
variable "ingress_class" {}
variable "host" {}
variable "whitelist_source_range_cidrs" {}
variable "rate_limit_rps" {}
variable "rate_limit_burst" {}
variable "extra_annotations" {}
variable "enable_network_policy" {}
variable "aks_name" {}
variable "resource_group" {}
variable "k8s_namespace" {}
variable "ssl_secret_name" {}

variable "paths" {
  description = "List of paths to expose for the single host."
  type = list(object({
    path         : string
    path_type    : string # "Prefix" or "Exact"
    service_name : string
    service_port : number
    ingress_name : string
  }))
}