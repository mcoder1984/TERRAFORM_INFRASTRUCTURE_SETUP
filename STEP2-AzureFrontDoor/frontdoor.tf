# Front Door Profile
resource "azurerm_cdn_frontdoor_profile" "this" {
  name                = local.afd_profile_name
  resource_group_name = local.rg_name
  sku_name            = "Standard_AzureFrontDoor"
}

# Front Door Endpoint
resource "azurerm_cdn_frontdoor_endpoint" "this" {
  name                     = local.afd_endpoint_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
}
