resource "azurerm_kubernetes_cluster" "aks" {
  name                              = var.aks_name
  location                          = local.rg_location
  resource_group_name               = local.rg_name
  dns_prefix                        = var.dns_prefix
  kubernetes_version                = var.kubernetes_version
  sku_tier                          = var.sku_tier
  node_os_upgrade_channel           = "NodeImage"
  role_based_access_control_enabled = true

  maintenance_window_node_os {
    frequency   = "Weekly" # Daily | Weekly | AbsoluteMonthly | RelativeMonthly
    day_of_week = "Sunday"
    interval    = 1
    duration    = 4 # hours
    start_time  = "22:00"
    utc_offset  = "+00:00" # strongly recommended
  }

  default_node_pool {
    name                 = "default"
    vm_size              = var.vm_size
    auto_scaling_enabled = true
    min_count            = 1
    max_count            = 3
    max_pods             = 250
    orchestrator_version = var.kubernetes_version
    os_sku               = "Ubuntu"
    temporary_name_for_rotation = "npdefault"
    node_labels = {
      environment = "production"
    }
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin      = "azure"
    network_policy      = "azure"
    network_plugin_mode = "overlay"
    outbound_type       = "loadBalancer"
    load_balancer_sku   = "standard"
    load_balancer_profile {
      # managed_outbound_ip_count = 1
      outbound_ip_address_ids   = [azurerm_public_ip.nginx_ip.id]
    }
  }

  tags = {
    Environment = "Development"
    Project     = "XSPOT360"
  }

    depends_on = [
        azurerm_resource_group.rg,
        azurerm_public_ip.nginx_ip
    ]
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  principal_id         = azurerm_kubernetes_cluster.aks.kubelet_identity[0].object_id
  role_definition_name = "AcrPull"
  scope                = azurerm_container_registry.acr.id
}


resource "azurerm_role_assignment" "aks_network_on_pip_rg" {
  scope                = azurerm_resource_group.rg.id  # RG where azurerm_public_ip.nginx_ip lives
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.aks.identity[0].principal_id
}