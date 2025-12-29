resource "kubernetes_secret" "azure_file_secret" {
  metadata {
    name = "azure-file-secret"
    namespace = var.target_namespace
  }
  data = {
    azurestorageaccountname = azurerm_storage_account.storage.name
    azurestorageaccountkey  = azurerm_storage_account.storage.primary_access_key
  }
  type = "Opaque"
  depends_on = [
    azurerm_storage_account.storage,
    azurerm_storage_share.share,
    data.azurerm_kubernetes_cluster.aks
  ]
}


resource "kubernetes_manifest" "azurefile-pv" {
  manifest = {
    apiVersion = "v1"
    kind       = "PersistentVolume"
    metadata = {
      name = "azurefile-pv"
    }
    spec = {
      capacity = {
        storage = "5Gi"
      }
      accessModes                   = ["ReadWriteMany"]
      persistentVolumeReclaimPolicy = "Retain"
      storageClassName              = "azurefile-csi"
      csi = {
        driver       = "file.csi.azure.com"
        volumeHandle = "${azurerm_storage_account.storage.name}#${azurerm_storage_share.share.name}"
        volumeAttributes = {
          secretName     = "azure-file-secret"
          shareName      = var.file_share_name
          storageAccount = azurerm_storage_account.storage.name
        }
        nodeStageSecretRef = {
          name      = "azure-file-secret"
          namespace = var.target_namespace
        }
      }
    }
  }

  depends_on = [
    kubernetes_secret.azure_file_secret
  ]
}

resource "kubernetes_manifest" "azurefile_pvc" {
  manifest = {
    apiVersion = "v1"
    kind       = "PersistentVolumeClaim"
    metadata = {
      name      = "azurefile-pvc"
      namespace = var.target_namespace
    }
    spec = {
      accessModes = ["ReadWriteMany"]
      resources = {
        requests = {
          storage = "5Gi"
        }
      }
      storageClassName = "azurefile-csi"
      volumeName = kubernetes_manifest.azurefile-pv.manifest.metadata.name
    }
  }

  depends_on = [
    kubernetes_manifest.azurefile-pv
  ]
}