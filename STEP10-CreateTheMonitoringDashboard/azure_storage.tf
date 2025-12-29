data "azurerm_storage_account" "this" {
  name                = var.storage_account_name
  resource_group_name = var.storage_account_rg
}

resource "azurerm_storage_container" "loki" {
  name                  = var.loki_container_name
  storage_account_id  = data.azurerm_storage_account.this.id
  container_access_type = "private"
}

# Kubernetes secret for Loki
resource "kubernetes_secret" "loki_azure" {
  metadata {
    name      = "loki-azure-secret"
    namespace = "monitoring"
  }

  data = {
    AZURE_STORAGE_ACCOUNT_NAME = data.azurerm_storage_account.this.name
    AZURE_STORAGE_ACCOUNT_KEY  = data.azurerm_storage_account.this.primary_access_key
  }

  type = "Opaque"

    depends_on = [azurerm_storage_container.loki]
}

output "storage_account_primary_key" {
  value     = data.azurerm_storage_account.this.primary_access_key
  sensitive = true
}
