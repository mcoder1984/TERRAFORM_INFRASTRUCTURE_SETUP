resource "kubernetes_config_map" "monitor-dashboard" {
  metadata {
    name      = "monitor-cluster-logs-and-metrics"
    namespace = var.monitoring_namespace
    labels = { grafana_dashboard = "1" }
  }
  data = {
    "monitor-dashboard.json" = file("${path.module}/dashboards/monitor-dashboard.json")
  }
}
