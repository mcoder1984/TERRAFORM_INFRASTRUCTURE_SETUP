resource "azurerm_resource_group" "storage_rg" {
  location = var.storage_location
  name     = var.storage_account_group_name
}

resource "azurerm_storage_account" "storage" {
  name                     = var.storage_account_name
  resource_group_name      = var.storage_account_group_name
  location                 = var.storage_location
  account_tier             = "Standard"
  account_replication_type = "LRS"

  tags = {
    environment = "aks-files"
  }

    depends_on = [
        azurerm_resource_group.storage_rg
    ]
}


resource "azurerm_storage_share" "share" {
  name               = var.file_share_name
  quota              = 50
  storage_account_id = azurerm_storage_account.storage.id
  depends_on = [
    azurerm_storage_account.storage
  ]
}
