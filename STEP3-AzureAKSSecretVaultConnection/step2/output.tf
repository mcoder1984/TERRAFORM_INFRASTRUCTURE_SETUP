output "azure_identity_client_id" {
  value       = data.azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
}