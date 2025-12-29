locals {
  # Base security-focused annotations
  base_annotations = {
    "kubernetes.io/ingress.class" = var.ingress_class

    # TLS + HSTS
    "nginx.ingress.kubernetes.io/ssl-redirect"            = "true"
    "nginx.ingress.kubernetes.io/hsts"                    = "true"
    "nginx.ingress.kubernetes.io/hsts-max-age"            = "31536000"      # 1 year
    "nginx.ingress.kubernetes.io/hsts-include-subdomains" = "true"
    "nginx.ingress.kubernetes.io/hsts-preload"            = "true"

    "nginx.ingress.kubernetes.io/proxy-cache"                = "off"
    "nginx.ingress.kubernetes.io/proxy-buffering"            = "off"
    "nginx.ingress.kubernetes.io/proxy-request-buffering"    = "off"
    "nginx.ingress.kubernetes.io/proxy-ignore-cache-control" = "true"

    "nginx.ingress.kubernetes.io/server-snippet" = <<-EOF
    add_header Cache-Control "no-store, no-cache, must-revalidate, max-age=0" always;
    add_header Pragma "no-cache" always;
    add_header Expires "0" always;
EOF


    # Keep request bodies small by default for APIs
    "nginx.ingress.kubernetes.io/proxy-body-size"         = "1m"

    # ✅ Forward real client IP
    "nginx.ingress.kubernetes.io/use-forwarded-headers"   = "true"
    "nginx.ingress.kubernetes.io/enable-real-ip"          = "true"
    "nginx.ingress.kubernetes.io/real-ip-header"          = "X-Forwarded-For"
    "nginx.ingress.kubernetes.io/set-real-ip-from"        = "0.0.0.0/0"
    "nginx.ingress.kubernetes.io/proxy-real-ip-cidr"      = "0.0.0.0/0"

    # ✅ Keep WebSocket connections alive (disable timeouts + buffering)
    "nginx.ingress.kubernetes.io/proxy-read-timeout"      = "3600"
    "nginx.ingress.kubernetes.io/proxy-send-timeout"      = "3600"
    "nginx.ingress.kubernetes.io/proxy-buffering"         = "off"
    "nginx.ingress.kubernetes.io/proxy-request-buffering" = "off"
    "nginx.ingress.kubernetes.io/websocket-services"      = "*" # applies to all services with Upgrade headers

    # Deny methods other than GET/POST and add basic security headers
    "nginx.ingress.kubernetes.io/configuration-snippet" = <<-EOT
      if ($request_method !~ ^(GET|POST|OPTIONS|DELETE)$) { return 405; }
      add_header X-Content-Type-Options "nosniff" always;
      add_header X-Frame-Options "DENY" always;
      add_header Referrer-Policy "no-referrer" always;
    EOT
  }

  # Optional annotations derived from variables
  conditional_annotations = merge(
      length(var.whitelist_source_range_cidrs) > 0 ? {
      "nginx.ingress.kubernetes.io/whitelist-source-range" = join(",", var.whitelist_source_range_cidrs)
    } : {},
      var.rate_limit_rps > 0 ? {
      "nginx.ingress.kubernetes.io/limit-rps"   = tostring(var.rate_limit_rps)
      "nginx.ingress.kubernetes.io/limit-burst" = tostring(var.rate_limit_burst)
    } : {}
  )

  # Merge user-provided overrides last
  annotations = merge(local.base_annotations, local.conditional_annotations, var.extra_annotations)
}


#the following has been used for Rabbit MQ
#
#
# locals {
#   # Base security-focused annotations
#   base_annotations = {
#     "kubernetes.io/ingress.class"                      = var.ingress_class
#     "nginx.ingress.kubernetes.io/rewrite-target"       = "/"
#
#     # TLS + HSTS
#     "nginx.ingress.kubernetes.io/ssl-redirect"         = "true"
#     "nginx.ingress.kubernetes.io/hsts"                 = "true"
#     "nginx.ingress.kubernetes.io/hsts-max-age"         = "31536000"      # 1 year
#     "nginx.ingress.kubernetes.io/hsts-include-subdomains" = "true"
#     "nginx.ingress.kubernetes.io/hsts-preload"         = "true"
#
#     # Keep request bodies small by default for APIs
#     "nginx.ingress.kubernetes.io/proxy-body-size"      = "1m"
#
#     # Location-specific config
#     "nginx.ingress.kubernetes.io/configuration-snippet" = <<-EOT
#       # Allow only GET/POST, block others
#       if ($request_method !~ ^(GET|POST|PUT)$) { return 405; }
#
#       # Add security headers
#       add_header X-Content-Type-Options "nosniff" always;
#       add_header X-Frame-Options "DENY" always;
#       add_header Referrer-Policy "no-referrer" always;
#
#       # Fix RabbitMQ Management asset paths under /broker
#       sub_filter_once off;
#       sub_filter 'href="/' 'href="/';
#       sub_filter 'src="/' 'src="/';
#     EOT
#   }
#
#   # Optional annotations derived from variables
#   conditional_annotations = merge(
#       length(var.whitelist_source_range_cidrs) > 0 ? {
#       "nginx.ingress.kubernetes.io/whitelist-source-range" = join(",", var.whitelist_source_range_cidrs)
#     } : {},
#       var.rate_limit_rps > 0 ? {
#       "nginx.ingress.kubernetes.io/limit-rps"   = tostring(var.rate_limit_rps)
#       "nginx.ingress.kubernetes.io/limit-burst" = tostring(var.rate_limit_burst)
#     } : {}
#   )
#
#   annotations = merge(local.base_annotations, local.conditional_annotations, var.extra_annotations)
# }
