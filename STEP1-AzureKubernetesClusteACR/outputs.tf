
output "ingress_ip" {
  value = azurerm_public_ip.nginx_ip.ip_address
}

output "ingress_fqdn" {
  value = azurerm_public_ip.nginx_ip.fqdn
}

# Azure DNS nameservers to configure at your domain registrar
output "azure_dns_nameservers" {
  description = "Set these NS records at your domain registrar to delegate the zone to Azure DNS."
  value       = azurerm_dns_zone.zone.name_servers
}

# The FQDN of your application record
output "app_record_fqdn" {
  description = "The fully-qualified DNS name for your app."
  value       = azurerm_dns_a_record.app.fqdn
}

# If you created the www CNAME, show it too
output "www_record_fqdn" {
  description = "The fully-qualified DNS name for www (if enabled)."
  value       = try(azurerm_dns_cname_record.www[0].fqdn, null)
}

# Helpful: the underlying Azure public IP address and its Azure-provided FQDN
output "public_ip_address" {
  description = "The IPv4 address of the Azure Public IP."
  value       = azurerm_public_ip.nginx_ip.ip_address
}

output "public_ip_fqdn" {
  description = "Azure-assigned FQDN from the Public IP (optional to use)."
  value       = azurerm_public_ip.nginx_ip.fqdn
}
