# resource "kubernetes_network_policy_v1" "only_from_ingress" {
#   count = var.enable_network_policy ? 1 : 0
#
#   metadata {
#     name      = "${var.ingress_name}-from-nginx-only"
#     namespace = var.k8s_namespace
#   }
#
#   spec {
#     pod_selector {} # all pods in this namespace
#
#     ingress {
#       # Allow traffic from the ingress controller namespace
#       from {
#         namespace_selector {
#           match_labels = {
#             "kubernetes.io/metadata.name" = "ingress-nginx" # <- controller namespace
#           }
#         }
#         pod_selector {
#           match_labels = {
#             "app.kubernetes.io/name" = "ingress-nginx"
#           }
#         }
#       }
#
#       # (Optional) also allow same-namespace pod-to-pod
#       from {
#         namespace_selector {
#           match_labels = {
#             "kubernetes.io/metadata.name" = var.k8s_namespace
#           }
#         }
#       }
#     }
#
#     policy_types = ["Ingress"]
#   }
# }
