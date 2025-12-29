locals {
  registry_username  = data.azurerm_container_registry.acr.admin_username
  registry_password  = data.azurerm_container_registry.acr.admin_password
  aks_resource_group_id = data.azurerm_resource_group.aks_group.id
}


resource "time_static" "now" {}

resource "random_integer" "suffix" {
  min = 0
  max = 300
}