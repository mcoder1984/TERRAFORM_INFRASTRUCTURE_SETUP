output "grafana_url" {
  value = "https://${var.grafana_host}${trimspace(var.grafana_path)}"
}
output "grafana_admin_username" {
  value = "admin"
}
output "grafana_admin_password_note" {
  value = "Password set from var.grafana_admin_password (sensitive output not printed)."
}
