locals {
  common_tags = merge(
    {
      environment = var.environment
      workload    = var.workload
      managed_by  = "terraform"
    },
    var.tags
  )

  entra_log_categories = [
    "AuditLogs",
    "ManagedIdentitySignInLogs",
    "NonInteractiveUserSignInLogs",
    "RiskyServicePrincipals",
    "RiskyUsers",
    "ServicePrincipalRiskEvents",
    "ServicePrincipalSignInLogs",
    "SignInLogs",
    "UserRiskEvents",
  ]

  ampls_required_dns_zones = [
    "privatelink.monitor.azure.com",
    "privatelink.oms.opinsights.azure.com",
    "privatelink.ods.opinsights.azure.com",
    "privatelink.agentsvc.azure-automation.net",
    "privatelink.blob.core.windows.net"
  ]

  ampls_dns_zone_ids = [
    for zone in local.ampls_required_dns_zones : var.private_dns_zone_ids[zone]
    if contains(keys(var.private_dns_zone_ids), zone)
  ]

  enable_ampls_pe  = length(local.ampls_dns_zone_ids) == length(local.ampls_required_dns_zones)
  enable_vhub_conn = var.virtual_hub_id != null && var.virtual_hub_id != ""
}
