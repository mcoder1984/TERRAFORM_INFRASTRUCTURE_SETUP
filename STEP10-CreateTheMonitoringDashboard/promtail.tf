# resource "helm_release" "promtail" {
#   name       = "promtail"
#   repository = "https://grafana.github.io/helm-charts"
#   chart      = "promtail"
#   version    = "6.15.3"
#   namespace  = var.monitoring_namespace
#   values = [yamlencode({
#     config = {
#       clients = [{ url = "http://loki.${var.monitoring_namespace}.svc.cluster.local:3100/loki/api/v1/push" }]
#       snippets = { pipelineStages = [ { docker = {} }, { cri = {} } ] }
#       scrape_configs = [
#         { job_name = "kubernetes-pods",
#           kubernetes_sd_configs = [{ role = "pod" }],
#           pipeline_stages = [ { cri = {} } ],
#           relabel_configs = [
#             { source_labels = ["__meta_kubernetes_pod_node_name"], target_label = "node" },
#             { source_labels = ["__meta_kubernetes_namespace"],      target_label = "namespace" },
#             { source_labels = ["__meta_kubernetes_pod_name"],       target_label = "pod" },
#             { source_labels = ["__meta_kubernetes_pod_container_name"], target_label = "container" },
#             { source_labels = ["__meta_kubernetes_pod_label_app_kubernetes_io_name"], target_label = "app" }
#           ]
#         },
#         { job_name = "ingress-nginx",
#           static_configs = [{ targets = ["localhost"], labels = { job = "ingress-nginx", __path__ = "/var/log/containers/*ingress-nginx-controller*.log" } }],
#           pipeline_stages = [
#             { cri = {} },
#             { json = { expressions = { ts = "", remote_addr="", xff="", method="", host="", uri="", status="", bytes_sent="", request_time="", upstream_addr="", namespace="", ingress="", service="", pod="", user_agent="", request_id="" } } },
#             { labels = { remote_addr="", method="", status="", host="", namespace="", ingress="", service="", pod="" } }
#           ]
#         }
#       ]
#     },
#     serviceMonitor = { enabled = true }
#   })]
#   depends_on = [helm_release.loki]
# }
