variable "aks_name" {}
variable "aks_group_name" {}
variable "target_namespace" {}
variable "tenant_id" {}
variable "subscription_id" {}
variable "storage_account_group_name" {}
variable "file_share_name" {
  default = "aksshare"
}
variable "storage_location" {}
variable "storage_account_name" {}