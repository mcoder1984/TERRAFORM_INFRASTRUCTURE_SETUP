#
# data "azurerm_key_vault" "key_vault" {
#   name                = var.vault_name
#   resource_group_name = var.vault_resource_group
# }
#
# # Grant read-only secret rights to AKS kubelet identity
# resource "azurerm_role_assignment" "aks_kv_ro" {
#   scope                = data.azurerm_key_vault.key_vault.id
#   role_definition_name = "Key Vault Secrets User" # read secret contents only
#   principal_id         = data.azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
#
#   depends_on = [
#     data.azurerm_key_vault.key_vault
#   ]
# }
