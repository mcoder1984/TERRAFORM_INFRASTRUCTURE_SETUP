resource "azurerm_public_ip" "nginx_ip" {
  name                = "nginx-static-ip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  ddos_protection_mode = "Disabled"
  domain_name_label = var.domain_name_label
  domain_name_label_scope = "SubscriptionReuse"

  depends_on = [azurerm_resource_group.rg]
}

# --- DNS Zone for your custom domain (e.g., example.com) ---
resource "azurerm_dns_zone" "zone" {
  name                = var.custom_domain
  resource_group_name = var.resource_group_name
  tags                = var.tags

  depends_on = [azurerm_resource_group.rg]
}

# --- Alias A record (root/apex or a subdomain) pointing to the Public IP ---
# For apex/root, set var.record_name = "@"
resource "azurerm_dns_a_record" "app" {
  name                = var.record_name
  zone_name           = azurerm_dns_zone.zone.name
  resource_group_name = azurerm_dns_zone.zone.resource_group_name
    ttl                 = 300

  # Alias to the Public IP (no TTL required for alias)
  target_resource_id  = azurerm_public_ip.nginx_ip.id

  tags = var.tags
}

# --- Optional 'www' CNAME -> apex ---
resource "azurerm_dns_cname_record" "www" {
  count               = var.create_www_cname ? 1 : 0
  name                = "www"
  zone_name           = azurerm_dns_zone.zone.name
  resource_group_name = azurerm_dns_zone.zone.resource_group_name
  ttl                 = 300

  # Point 'www' to the apex (which resolves via the alias A record)
  record              = azurerm_dns_a_record.app.fqdn

  tags = var.tags
}

# doc-fe66z978e3b8