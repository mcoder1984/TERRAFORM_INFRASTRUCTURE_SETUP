# Default route: everything to DEV; ruleset attaches here
resource "azurerm_cdn_frontdoor_route" "default" {
  name                          = "default-route"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.this.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.groups["dev"].id
  cdn_frontdoor_origin_ids      = [azurerm_cdn_frontdoor_origin.origins["dev"].id]
  cdn_frontdoor_rule_set_ids    = [azurerm_cdn_frontdoor_rule_set.routing.id]

  patterns_to_match      = ["/*"]
  https_redirect_enabled = false
  supported_protocols    = ["Http", "Https"]
  forwarding_protocol    = "HttpOnly"
  link_to_default_domain = true
  enabled                = true
}
