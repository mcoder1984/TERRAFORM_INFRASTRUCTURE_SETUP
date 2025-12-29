data "template_file" "secret_provider_class" {
  template = file("./templates/server-provider.yaml.tfpl")

  vars = {
    name                     = "azure-kv-provider"
    namespace                = var.namespace
    user_assigned_identity_id = data.azurerm_kubernetes_cluster.aks.kubelet_identity[0].client_id
    subscription_id          = var.subscription_id
    vault_name               = var.vault_name
    tenant_id                = var.tenant_id
    secrets                  = jsonencode(var.secrets)
    secret_objects           = jsonencode(var.secret_objects)
  }
}


resource "kubernetes_manifest" "secret_provider_class" {
  manifest = yamldecode(data.template_file.secret_provider_class.rendered)
}