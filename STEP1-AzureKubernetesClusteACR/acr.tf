resource "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = local.rg_name
  location            = local.rg_location
  sku                 = "Standard"
  admin_enabled       = true
}

resource "null_resource" "import_controller" {
  depends_on = [azurerm_container_registry.acr]
  triggers = {
    acr_id = azurerm_container_registry.acr.id # re-run if ACR is recreated
  }
  provisioner "local-exec" {
    command = "az acr import --name ${var.acr_name} --source registry.k8s.io/ingress-nginx/controller:v1.8.0 --image ingress-nginx/controller:v1.8.0"
  }
}

resource "null_resource" "import_patch" {
  depends_on = [azurerm_container_registry.acr]
  triggers = {
    acr_id = azurerm_container_registry.acr.id # re-run if ACR is recreated
  }
  provisioner "local-exec" {
    command = "az acr import --name ${var.acr_name} --source registry.k8s.io/ingress-nginx/kube-webhook-certgen:v20230407 --image ingress-nginx/kube-webhook-certgen:v20230407"
  }
}

resource "null_resource" "import_defaultbackend" {
  depends_on = [azurerm_container_registry.acr]
  triggers = {
    acr_id = azurerm_container_registry.acr.id # re-run if ACR is recreated
  }
  provisioner "local-exec" {
    command = "az acr import --name ${var.acr_name} --source registry.k8s.io/defaultbackend-amd64:1.5 --image defaultbackend-amd64:1.5"
  }
}
