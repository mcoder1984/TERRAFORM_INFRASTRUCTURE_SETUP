resource "azuread_application" "sp_gh_actions" {
  display_name = "TERRAFORM_GITHUB_ACTIONS_${var.environment}_${time_static.now.unix}"
}

resource "azuread_service_principal" "sp_gh_actions" {
  client_id = azuread_application.sp_gh_actions.client_id
}

resource "azuread_service_principal_password" "sp_gh_actions" {
  service_principal_id = azuread_service_principal.sp_gh_actions.id
}

resource "azurerm_role_assignment" "sp_role" {
  scope                = local.aks_resource_group_id
  role_definition_name = "Contributor"
  principal_id         = azuread_service_principal.sp_gh_actions.object_id
}