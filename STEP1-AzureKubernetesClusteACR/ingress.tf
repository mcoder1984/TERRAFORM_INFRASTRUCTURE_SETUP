# Optional: keep values tidy in one place
locals {
  ingress_nginx_values = {
    controller = {
      replicaCount = 2
      nodeSelector = {
        "kubernetes.io/os" = "linux"
      }
      image = {
        registry = azurerm_container_registry.acr.login_server
        image    = "ingress-nginx/controller"
        tag      = "v1.8.0"
        digest   = ""
      }

      # ✅ Tell ingress-nginx to emit JSON access logs (client IP, method, uri, status, etc.)
      # config = {
      #   "enable-access-log"      = "true"
      #   "log-format-escape-json" = "true"
      #   "log-format-upstream"    = "{\"ts\":\"$time_iso8601\",\"remote_addr\":\"$remote_addr\",\"xff\":\"$http_x_forwarded_for\",\"request_id\":\"$req_id\",\"method\":\"$request_method\",\"host\":\"$host\",\"uri\":\"$request_uri\",\"status\":$status,\"bytes_sent\":$bytes_sent,\"referrer\":\"$http_referer\",\"user_agent\":\"$http_user_agent\",\"request_time\":$request_time,\"upstream_addr\":\"$upstream_addr\",\"upstream_status\":\"$upstream_status\",\"namespace\":\"$namespace\",\"ingress\":\"$ingress_name\",\"service\":\"$service_name\",\"pod\":\"$pod_name\"}"
      # }

      service = {
        annotations = {
          "service.beta.kubernetes.io/azure-load-balancer-health-probe-request-path" = "/healthz"
          "service.beta.kubernetes.io/azure-load-balancer-resource-group" = local.rg_name
          "service.beta.kubernetes.io/azure-pip-name" = azurerm_public_ip.nginx_ip.name
        }
        externalTrafficPolicy = "Local"
        loadBalancerIP        = azurerm_public_ip.nginx_ip.ip_address
      }
    }
    defaultBackend = {
      nodeSelector = {
        "kubernetes.io/os" = "linux"
      }
      image = {
        registry = azurerm_container_registry.acr.login_server
        image    = "defaultbackend-amd64"
        tag      = "1.5"
        digest  = ""
      }
    }
  }
}

resource "helm_release" "ingress_nginx" {
  name             = "ingress-nginx"
  repository       = "https://kubernetes.github.io/ingress-nginx"
  chart            = "ingress-nginx"
  # Pin the chart if you want reproducibility; 4.10.x typically matches controller v1.8.x
  # version        = "4.10.0"
  namespace        = "ingress-nginx-controller"
  create_namespace = true

  # Pass a real YAML values document (no dotted keys, no escaping)
  values = [yamlencode(local.ingress_nginx_values)]

  # Ensure required infra exists first (especially if you import images to ACR/IP beforehand)
  depends_on = [
    azurerm_public_ip.nginx_ip,
    azurerm_container_registry.acr,
    null_resource.import_controller,
    null_resource.import_patch,
    null_resource.import_defaultbackend,
    azurerm_role_assignment.aks_acr_pull
  ]
}
