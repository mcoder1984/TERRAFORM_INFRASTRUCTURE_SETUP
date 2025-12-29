resource "helm_release" "csi_secrets_store_combined" {
  name       = "csi-secrets-store-provider-azure"
  namespace  = "kube-system"
  repository = "https://azure.github.io/secrets-store-csi-driver-provider-azure/charts"
  chart      = "csi-secrets-store-provider-azure"

  # Optional: pin to specific version
  # version = "1.4.3"

  create_namespace = false
  wait             = true
  atomic           = true
  cleanup_on_fail  = true
  timeout          = 600

  # Set values for driver (nested under 'secrets-store-csi-driver')
  set {
    name  = "secrets-store-csi-driver.syncSecret.enabled"
    value = "true"
  }

  set {
    name  = "secrets-store-csi-driver.enableSecretRotation"
    value = "true"
  }

  set {
    name  = "linux.providers.azure.enabled"
    value = "true"
  }

  depends_on = [
    data.azurerm_kubernetes_cluster.aks,
    azurerm_key_vault.key_vault
  ]
}
