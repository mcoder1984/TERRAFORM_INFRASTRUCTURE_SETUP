data "kubernetes_secret" "existing_tls" {
  metadata {
    name      = var.existing_tls_secret_name
    namespace = var.existing_tls_secret_namespace
  }
}

resource "kubernetes_secret" "grafana_tls" {
  metadata {
    name      = var.existing_tls_secret_name
    namespace = var.monitoring_namespace
  }
  type = "kubernetes.io/tls"
  data = {
    "tls.crt" = data.kubernetes_secret.existing_tls.data["tls.crt"]
    "tls.key" = data.kubernetes_secret.existing_tls.data["tls.key"]
  }

    depends_on = [kubernetes_namespace.monitoring]
}
