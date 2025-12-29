resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# Use these everywhere
locals {
  rg_name     = azurerm_resource_group.rg.name
  rg_location = azurerm_resource_group.rg.location
}

