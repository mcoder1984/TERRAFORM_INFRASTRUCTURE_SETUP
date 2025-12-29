locals {
  branch = var.environment == "test" ? "development" : "production"
}


resource "github_repository_file" "workflow" {
  for_each = data.github_repository.repo
  repository = each.value.name
  branch     = local.branch
  file       = ".github/workflows/deploy-${local.branch}.yaml"
  content = templatefile("${path.module}/templates/workflow.yaml.tftpl", {
    branch     = var.environment == "test" ? "development" : "production"
    registry         = data.azurerm_container_registry.acr.login_server
    image_name       = lower(replace(each.value.name, "_", "-"))
    deployment_name  = lower("${replace(each.value.name, "_", "-")}-deployment")
    k8s_namespace    = var.k8s_namespace
    aks_cluster_name = data.azurerm_kubernetes_cluster.aks.name
    resource_group   = data.azurerm_resource_group.aks_group.name
    registry_username_secret = "REGISTRY_USERNAME_${upper(replace(var.tenant_id, "-", "")) }_${upper(var.environment)}"
    registry_password_secret = "REGISTRY_PASSWORD_${upper(replace(var.tenant_id, "-", "")) }_${upper(var.environment)}"
    azure_credentials_secret = "AZURE_CREDENTIALS_${upper(replace(var.tenant_id, "-", "")) }_${upper(var.environment)}"
    environment = var.environment
  })
  commit_message      = "Add deployment workflow"
  commit_author       = "Terraform"
  commit_email        = "terraform@example.com"
  overwrite_on_create = true
  depends_on = [
    data.azurerm_kubernetes_cluster.aks,
    data.azurerm_resource_group.aks_group
  ]
}

