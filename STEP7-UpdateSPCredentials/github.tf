data "github_repository" "repo" {
  for_each   = toset(var.github_repos)
  name       = each.value
  depends_on = [
    azuread_service_principal.sp_gh_actions
  ]
}

resource "github_actions_secret" "azure_credentials" {
  for_each = data.github_repository.repo
  repository  = each.value.name
  secret_name = "AZURE_CREDENTIALS_${upper(replace(var.tenant_id, "-", "")) }_${upper(var.environment)}"
  plaintext_value = jsonencode({
    clientId       = azuread_application.sp_gh_actions.client_id
    clientSecret   = azuread_service_principal_password.sp_gh_actions.value
    subscriptionId = var.subscription_id
    tenantId       = var.tenant_id
  })
}

resource "github_actions_secret" "registry_username" {
  for_each = data.github_repository.repo
  repository      = each.value.name
  secret_name     = "REGISTRY_USERNAME_${upper(replace(var.tenant_id, "-", "")) }_${upper(var.environment)}"
  plaintext_value = data.azurerm_container_registry.acr.admin_username
}

resource "github_actions_secret" "registry_password" {
  for_each = data.github_repository.repo
  repository      = each.value.name
  secret_name     = "REGISTRY_PASSWORD_${upper(replace(var.tenant_id, "-", "")) }_${upper(var.environment)}"
  plaintext_value = data.azurerm_container_registry.acr.admin_password
}
