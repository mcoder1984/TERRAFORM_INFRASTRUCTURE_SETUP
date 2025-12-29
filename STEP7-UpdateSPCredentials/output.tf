output "sp_gh_actions" {
  value = azuread_application.sp_gh_actions
}

output "sp_gh_actions_password" {
  value     = azuread_service_principal_password.sp_gh_actions.value
  sensitive = true
}

output "sp_gh_actions_object_id" {
  value = azuread_service_principal.sp_gh_actions.object_id
}

output "registry_username" {
  value = local.registry_username
}

output "registry_password" {
  value     = local.registry_password
  sensitive = true
}

