output "acr_login_server" {
  value = data.azurerm_container_registry.acr.login_server
}

output "acr_username" {
  value = local.registry_username
}

output "acr_password" {
  value = local.registry_password
}

output "aks_resource_group_id" {
  value = local.aks_resource_group_id
}

output "full_repos_list" {
  value = {
    for k, v in data.github_repository.repo : k => v.html_url
  }
}
