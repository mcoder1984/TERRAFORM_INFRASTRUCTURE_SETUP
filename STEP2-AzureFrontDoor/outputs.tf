output "frontdoor_endpoint" {
  value = azurerm_cdn_frontdoor_endpoint.this.host_name
}
