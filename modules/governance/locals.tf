locals {
  common_tags = merge(
    {
      environment = var.environment
      workload    = var.workload
      managed_by  = "terraform"
    },
    var.tags
  )

  subscription_assignments = {
    management   = { sub_id = var.subscriptions.management, mg_id = azurerm_management_group.management.id }
    connectivity = { sub_id = var.subscriptions.connectivity, mg_id = azurerm_management_group.connectivity.id }
    identity     = { sub_id = var.subscriptions.identity, mg_id = azurerm_management_group.identity.id }
    lz_corp      = { sub_id = var.subscriptions.lz_corp, mg_id = azurerm_management_group.corp.id }
    lz_online    = { sub_id = var.subscriptions.lz_online, mg_id = azurerm_management_group.online.id }
    sandbox      = { sub_id = var.subscriptions.sandbox, mg_id = azurerm_management_group.sandbox.id }
  }

  pip_exempt_management_groups = {
    connectivity = {
      name         = "exempt-connectivity-pip"
      display_name = "Exempt Connectivity from Deny Public IP"
      mg_id        = azurerm_management_group.connectivity.id
    }
    online = {
      name         = "exempt-online-pip"
      display_name = "Exempt Online LZ from Deny Public IP"
      mg_id        = azurerm_management_group.online.id
    }
    sandbox = {
      name         = "exempt-sandbox-pip"
      display_name = "Exempt Sandbox from Deny Public IP"
      mg_id        = azurerm_management_group.sandbox.id
    }
  }
  
  policy_uami_roles = {
    monitoring_contributor    = "749f88d5-cbae-40b8-bcfc-e573ddc772fa"
    log_analytics_contributor = "92aaf0da-9dab-42b6-94a3-d43ce8d16293"
  }
}
