# resource "kubernetes_secret" "git_sync_creds" {
#   metadata {
#     name      = "git-sync-creds"
#     namespace = var.target_namespace
#   }
#
#   data = {
#     owner = base64encode(var.github_owner)
#     token = base64encode(var.github_access_token)
#   }
#
#   type = "Opaque"
# }
#
# resource "kubernetes_deployment" "git_sync" {
#   metadata {
#     name      = "git-sync"
#     namespace = var.target_namespace
#     labels = { app = "git-sync" }
#   }
#
#   spec {
#     replicas = 1
#
#     selector {
#       match_labels = {
#         app = "git-sync"
#       }
#     }
#
#     template {
#       metadata {
#         labels = {
#           app = "git-sync"
#         }
#       }
#
#       spec {
#         security_context {
#          # fs_group = 0777  # Allows mounted volume to be writable by git-sync (usually nobody group)
#           run_as_user  = 0
#           run_as_group = 0
#         }
#
#         container {
#           name  = "git-sync"
#           image = "k8s.gcr.io/git-sync/git-sync:v3.2.2"
#
#           env {
#             name  = "GIT_SYNC_REPO"
#             value = var.github_repo
#           }
#
#           env {
#             name  = "GIT_SYNC_BRANCH"
#             value = "master"
#           }
#
#           env {
#             name  = "GIT_SYNC_ROOT"
#             value = "/git"
#           }
#
#           env {
#             name  = "GIT_SYNC_WAIT"
#             value = "30"
#           }
#
#           env {
#             name  = "GIT_SYNC_DEPTH"
#             value = "1"
#           }
#
#           env {
#             name = "GIT_SYNC_USERNAME"
#             value = var.github_owner
#             # value_from {
#             #   secret_key_ref {
#             #     name = "git-sync-creds"
#             #     key  = "owner"
#             #   }
#             # }
#           }
#
#           env {
#             name = "GIT_SYNC_PASSWORD"
#             value = var.github_access_token
#             # value_from {
#             #   secret_key_ref {
#             #     name = "git-sync-creds"
#             #     key  = "token"
#             #   }
#             # }
#           }
#
#           volume_mount {
#             name       = "git-volume"
#             mount_path = "/git"
#           }
#         }
#
#         volume {
#           name = "git-volume"
#
#           persistent_volume_claim {
#             claim_name = kubernetes_manifest.azurefile_pvc.manifest.metadata.name
#           }
#         }
#       }
#     }
#   }
#
#   depends_on = [
#     kubernetes_manifest.azurefile_pvc,
#     kubernetes_secret.git_sync_creds
#   ]
# }
