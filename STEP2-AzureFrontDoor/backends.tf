# One origin group per backend (DEV, COPY2, COPY3)
resource "azurerm_cdn_frontdoor_origin_group" "groups" {
  for_each                 = local.origin_groups
  name                     = each.value
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.this.id

  health_probe {
    protocol            = "Http"
    path                = "/*"
    interval_in_seconds = 30
    request_type        = "GET"
  }

  load_balancing {
    sample_size                        = 4
    successful_samples_required        = 3
    additional_latency_in_milliseconds = 0
  }
}

# Origin per AKS FQDN mapped to its group by key
resource "azurerm_cdn_frontdoor_origin" "origins" {
  for_each                        = local.aks_hosts
  name                            = "origin-${each.key}"
  cdn_frontdoor_origin_group_id   = azurerm_cdn_frontdoor_origin_group.groups[each.key].id
  host_name                       = each.value
  origin_host_header              = each.value
  http_port                       = 80
  https_port                      = 443
  certificate_name_check_enabled  = true
  enabled                         = true
  priority                        = 1
  weight                          = 1000
}
