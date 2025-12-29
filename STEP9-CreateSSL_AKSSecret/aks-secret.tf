resource "kubernetes_secret" "tls_secret" {
  metadata {
    name      = var.ssl_secret_name
    namespace = var.k8s_namespace  # change to your namespace if needed
  }

  type = "kubernetes.io/tls"

  data = {
    "tls.crt" = var.crt_base64
    "tls.key" = var.key_base64
  }
}