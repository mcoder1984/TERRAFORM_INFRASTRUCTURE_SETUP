variable "subscription_id" {}
variable "tenant_id" {}
# Optional AKS identifiers (if you later want to fetch creds via data sources)
variable "aks_resource_group" {}
variable "aks_name" {}
variable "monitoring_namespace" {}
variable "storage_account_name" {}
variable "storage_account_rg" {}
variable "loki_container_name" {}
variable "logs_retention_days" {}
variable "metrics_retention_days" {}
variable "prometheus_pvc_size" {}
variable "storage_class_name" {}
variable "grafana_host" {}
variable "grafana_path" {}
variable "existing_tls_secret_name" {}
variable "existing_tls_secret_namespace" {}
variable "grafana_admin_password" {
  sensitive = true
}
