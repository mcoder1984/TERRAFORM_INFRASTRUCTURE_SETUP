# ACR Details

data "azurerm_container_registry" "acr" {
  name                = var.acr_name
  resource_group_name = var.acr_resource_group
}

data "azurerm_kubernetes_cluster" "aks" {
  name                = var.aks_name
  resource_group_name = var.resource_group
}


resource "github_repository_file" "deployment" {
  for_each = toset(var.github_repos)

  repository = each.value
  branch     = "development"
  file       = "deployments/deployment-${var.environment}.yaml"
  content = templatefile("${path.module}/templates/deployment.yaml.tftpl", {
    image_name       = lower(replace(each.value, "_", "-"))
    registry         = data.azurerm_container_registry.acr.login_server
    container_port   = var.container_port
    target_port = var.target_port
    environment_vars = jsonencode(var.env_vars)
    secrets          = jsonencode(var.secrets)
    deployment_name  = lower("${replace(each.value, "_", "-")}-deployment")
    secretProviderClassName = data.azurerm_kubernetes_cluster.aks.name
    namespace: var.k8s_namespace
  })
  commit_message      = "Add deployment manifest"
  commit_author       = "Terraform"
  commit_email        = "terraform@example.com"
  overwrite_on_create = true
}

