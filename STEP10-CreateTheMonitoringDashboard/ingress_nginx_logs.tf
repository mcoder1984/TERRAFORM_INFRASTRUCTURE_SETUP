# resource "kubernetes_config_map" "ingress_nginx_cfg" {
#   metadata {
#     name      = "ingress-nginx-controller"
#     namespace = var.existing_tls_secret_namespace
#     labels = {
#       "app.kubernetes.io/name" = "ingress-nginx"
#     }
#   }
#   data = {
#     "log-format-escape-json" = "true"
#     "log-format-upstream" = <<-EOT
#       {"ts":"$time_iso8601","remote_addr":"$remote_addr","xff":"$http_x_forwarded_for","request_id":"$req_id","method":"$request_method","host":"$host","uri":"$request_uri","status":$status,"bytes_sent":$bytes_sent,"referrer":"$http_referer","user_agent":"$http_user_agent","request_time":$request_time,"upstream_addr":"$upstream_addr","upstream_status":"$upstream_status","namespace":"$namespace","ingress":"$ingress_name","service":"$service_name","pod":"$proxy_upstream_name"}
#     EOT
#     "enable-access-log" = "true"
#   }
# }
