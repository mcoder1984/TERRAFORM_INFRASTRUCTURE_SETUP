data "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  resource_group_name = var.aks_resource_group
}

# we need to get the ip address of the ingress controller to access the application
data "azurerm_public_ip" "nginx_ip" {
  name                = "nginx-static-ip"
  resource_group_name = var.aks_resource_group
}