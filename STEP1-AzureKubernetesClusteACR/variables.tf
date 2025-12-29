variable "resource_group_name" {}
variable "location" {}
variable "aks_name" {}
variable "acr_name" {}
variable "dns_prefix" {}
variable "tenant_id" {}
variable "subscription_id" {}
variable "kubernetes_version" {}
variable "vm_size" {}
variable "sku_tier" {}
variable "domain_name_label" {}

variable "custom_domain" {
  description = "Your custom domain (zone), e.g., example.com"
  type        = string
}

variable "record_name" {
  description = "Record set name for the A record. Use '@' for apex, or e.g. 'app'"
  type        = string
  default     = "@"
}

variable "create_www_cname" {
  description = "Whether to create a www CNAME to the apex"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {
    Environment = "AKS Cluster"
  }
}

# vm_size: Standard_D4s_v3
# sku_tier: Standard
# kubernetes_version: 1.32.0
