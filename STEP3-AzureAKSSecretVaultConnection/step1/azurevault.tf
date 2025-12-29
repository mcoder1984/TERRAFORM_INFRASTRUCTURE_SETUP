# Create the resource group that will include the vault

data "azurerm_resource_group" "vault_rg" {
  name     = var.vault_resource_group
}

resource "azurerm_key_vault" "key_vault" {
  name                       = var.vault_name
  location                   = data.azurerm_resource_group.vault_rg.location
  resource_group_name        = data.azurerm_resource_group.vault_rg.name
  sku_name                   = "standard"
  tenant_id                  = var.tenant_id
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  # enable_rbac_authorization  = true # switch to RBAC
  rbac_authorization_enabled = true

  network_acls {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    ip_rules                   = [data.azurerm_public_ip.nginx_ip.ip_address,"93.109.94.245"] //80.244.28.140
    virtual_network_subnet_ids = []
  }

  tags = {
    environment = "TerraformDemo"
  }

  depends_on = [
    data.azurerm_resource_group.vault_rg
  ]
}

# Grant read-only secret rights to AKS kubelet identity
resource "azurerm_role_assignment" "aks_kv_ro" {
  scope                = azurerm_key_vault.key_vault.id
  role_definition_name = "Key Vault Secrets User" # read secret contents only
  principal_id         = data.azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}
