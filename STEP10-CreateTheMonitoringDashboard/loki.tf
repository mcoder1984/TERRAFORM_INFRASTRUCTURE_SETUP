# resource "helm_release" "loki" {
#   name       = "loki"
#   namespace  = var.monitoring_namespace
#   repository = "https://grafana.github.io/helm-charts"
#   chart      = "loki"
#   version    = "6.6.5"
#
#   timeout         = 600
#   wait            = true
#   atomic          = true
#   cleanup_on_fail = true
#
#   values = [yamlencode({
#     deploymentMode = "SingleBinary"
#
#     singleBinary = {
#       enabled  = true
#       replicas = 1
#
#       # ✅ AKS-friendly permissions for the mounted PVC
#       podSecurityContext = {
#         fsGroup = 10001
#       }
#       securityContext = {
#         runAsUser = 10001
#         runAsGroup = 10001
#         readOnlyRootFilesystem = false
#       }
#
#       persistence = {
#         enabled      = true
#         size         = "20Gi"
#         storageClass = var.storage_class_name
#       }
#     }
#
#     # disable scalable targets (required for filesystem)
#     backend = { replicas = 0 }
#     read    = { replicas = 0 }
#     write   = { replicas = 0 }
#
#     # keep footprint small: no caches/canary
#     resultsCache = { enabled = false }
#     chunksCache  = { enabled = false }
#     canary       = { enabled = false }
#
#     # gateway can stay enabled; set false if not needed
#     gateway = { enabled = true }
#
#     loki = {
#       auth_enabled = false
#
#       commonConfig = {
#         path_prefix        = "/var/loki"
#         replication_factor = 1
#         ring = { kvstore = { store = "inmemory" } }
#       }
#
#       # chart helper wants this block present even with filesystem
#       storage = {
#         type = "filesystem"
#         filesystem = {
#           chunks_directory = "/var/loki/chunks"
#           rules_directory  = "/var/loki/rules"
#         }
#         bucketNames = { chunks = "chunks", ruler = "ruler", admin = "admin" }
#       }
#
#       # actual Loki storage_config
#       storage_config = {
#         filesystem = {
#           chunks_directory = "/var/loki/chunks"
#           rules_directory  = "/var/loki/rules"
#         }
#         boltdb_shipper = {
#           active_index_directory = "/var/loki/index"
#           cache_location         = "/var/loki/boltdb-cache"
#           shared_store           = "filesystem"
#         }
#       }
#
#       # ✅ Loki 3.x schema
#       schemaConfig = {
#         configs = [{
#           from         = "2025-01-01"
#           store        = "boltdb-shipper"
#           object_store = "filesystem"
#           schema       = "v13"
#           index = { prefix = "index_", period = "24h" }
#         }]
#       }
#
#       rulerConfig = {
#         storage   = { type = "local" }
#         rule_path = "/var/loki/rules"
#       }
#     }
#
#     serviceMonitor = { enabled = true }
#   })]
#
#   depends_on = [kubernetes_namespace.monitoring]
# }
