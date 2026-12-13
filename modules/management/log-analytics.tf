module "azurerm_log_analytics_workspace" {
  source  = "Azure/avm-res-operationalinsights-workspace/azurerm"
  version = "~> 0.7"

  name      = module.naming.log_analytics_workspace.name
  location  = var.location
  parent_id = azurerm_resource_group.secops.id

  log_analytics_workspace_sku               = "PerGB2018"
  log_analytics_workspace_retention_in_days = var.retention_days
  log_analytics_workspace_daily_quota_gb    = 1

  lock = {
    kind = "CanNotDelete"
    name = "lock-${module.naming.log_analytics_workspace.name}"
  }

  enable_telemetry = false
  tags             = local.common_tags
}