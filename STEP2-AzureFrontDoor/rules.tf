# Ruleset attached to the route
resource "azurerm_cdn_frontdoor_rule_set" "routing" {
  name                     = "rsrouting"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id
}

# 1) Inject Application-Key header for ALL requests
resource "azurerm_cdn_frontdoor_rule" "header_injection" {
  name                      = "headerinjection"
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.routing.id
  order                     = 1

  actions {
    request_header_action {
      header_action = "Overwrite"
      header_name   = "Application-Key"
      value         = var.application_key_value
    }
  }
}



resource "azurerm_cdn_frontdoor_rule" "rules" {
  for_each = {
    for k, v in local.rules : k => v if v.backend_key != null
  }

  name                      = each.key
  order                     = each.value.order
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.routing.id

  conditions {
    request_uri_condition {
      operator     = "BeginsWith"
      match_values = each.value.path_match
    }

    dynamic "remote_address_condition" {
      for_each = length(each.value.geo_match) > 0 ? [1] : []
      content {
        operator     = "GeoMatch"
        match_values = each.value.geo_match
      }
    }
  }

  actions {
    route_configuration_override_action {
      cdn_frontdoor_origin_group_id      = azurerm_cdn_frontdoor_origin_group.groups[each.value.backend_key].id
      forwarding_protocol                = "MatchRequest"
      cache_behavior                     = "HonorOrigin"
      query_string_caching_behavior      = "IgnoreQueryString"
    }
  }

  depends_on = [
    azurerm_cdn_frontdoor_origin_group.groups,
    azurerm_cdn_frontdoor_origin.origins
  ]
}

