locals {
  # Names derived from project
  afd_profile_name  = "${var.project_name}-fd-profile"
  afd_endpoint_name = "${var.project_name}-fd-endpoint"

  # AKS ingress FQDNs
  aks_hosts = {
    dev   = "xspot360-dev.fqbuf4hsdxf6ewej.germanywestcentral.sysgen.cloudapp.azure.com"
  }

  # Origin-group names
  origin_groups = {
    dev   = "og-dev"
  }

  # Geo lists
  geo_copy2 = ["CY", "AE"]
  geo_dev   = ["CY", "DE", "ES"] # COPY2 wins for CY due to rule order
  
  rules = {
    "routedev" = {
      order       = 30
      path_match  = ["/app/*"]
      geo_match   = ["CY", "DE", "ES"]
      backend_key = "dev"
    }
  }
}
