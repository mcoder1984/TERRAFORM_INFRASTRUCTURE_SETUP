resource "kubernetes_ingress_v1" "api" {
  for_each = { for p in var.paths : p.ingress_name => p }

  metadata {
    name      = each.value.ingress_name
    namespace = var.k8s_namespace
    annotations = local.annotations
  }

  spec {
    ingress_class_name = var.ingress_class

    rule {
      host = var.host
      http {
        path {
          path      = each.value.path
          path_type = each.value.path_type
          backend {
            service {
              name = each.value.service_name
              port {
                number = each.value.service_port
              }
            }
          }
        }
      }
    }

    tls {
      hosts       = [var.host]
      secret_name = var.ssl_secret_name
    }
  }
}
