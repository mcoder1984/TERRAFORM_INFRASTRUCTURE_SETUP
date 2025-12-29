resource "helm_release" "kps" {
  name       = "kube-prometheus-stack"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = "66.2.2"
  namespace  = var.monitoring_namespace

  values = [yamlencode({
    prometheus = {
      prometheusSpec = {
        retention   = "${var.metrics_retention_days}d"
        storageSpec = {
          volumeClaimTemplate = {
            spec = {
              storageClassName = var.storage_class_name
              accessModes      = ["ReadWriteOnce"]
              resources        = { requests = { storage = var.prometheus_pvc_size } }
            }
          }
        }
      }
    }

    grafana = {
      adminPassword = var.grafana_admin_password

      # IMPORTANT: quote the key because it has a dot
      "grafana.ini" = {
        server = {
          root_url            = "https://${var.grafana_host}${trimspace(var.grafana_path)}"
          serve_from_sub_path = true
        }
      }

      additionalDataSources = [
        {
          name      = "Loki"
          type      = "loki"
          url       = "http://loki.${var.monitoring_namespace}.svc.cluster.local:3100"
          access    = "proxy"
          isDefault = false
        }
      ]

      sidecar = {
        dashboards = {
          enabled         = true
          label           = "grafana_dashboard"
          searchNamespace = var.monitoring_namespace
        }
      }

      ingress = {
        enabled          = true
        ingressClassName = "nginx"
        hosts            = [var.grafana_host]
        path             = var.grafana_path
        pathType         = "Prefix"
        tls = [{
          secretName = var.existing_tls_secret_name
          hosts      = [var.grafana_host]
        }]
        annotations = {
          "nginx.ingress.kubernetes.io/proxy-body-size" = "32m"
        }
      }
    }
  })]

  depends_on = [
    kubernetes_secret.grafana_tls,
    kubernetes_namespace.monitoring
  ]
}
