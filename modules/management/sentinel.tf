resource "azurerm_sentinel_log_analytics_workspace_onboarding" "this" {
  workspace_id                 = module.azurerm_log_analytics_workspace.resource_id
  customer_managed_key_enabled = var.sentinel_customer_managed_key_enabled
}

resource "azurerm_sentinel_data_connector_azure_security_center" "this" {
  name                       = "dc-defender-for-cloud"
  log_analytics_workspace_id = module.azurerm_log_analytics_workspace.resource_id
  depends_on                 = [azurerm_sentinel_log_analytics_workspace_onboarding.this]
}

resource "azurerm_monitor_aad_diagnostic_setting" "entra_logs" {
  name                       = "ds-entra-to-central-law"
  log_analytics_workspace_id = module.azurerm_log_analytics_workspace.resource_id

  dynamic "enabled_log" {
    for_each = toset(local.entra_log_categories)
    content {
      category = enabled_log.value
    }
  }

  depends_on = [azurerm_sentinel_log_analytics_workspace_onboarding.this]
}

resource "azurerm_sentinel_alert_rule_scheduled" "this" {
  for_each = local.sentinel_alert_rules

  name                       = each.value.name
  log_analytics_workspace_id = module.azurerm_log_analytics_workspace.resource_id
  display_name               = each.value.display_name
  description                = each.value.description
  severity                   = each.value.severity
  tactics                    = each.value.tactics
  enabled                    = true

  query             = each.value.query
  query_frequency   = each.value.query_frequency
  query_period      = each.value.query_period
  trigger_operator  = "GreaterThan"
  trigger_threshold = 0

  incident {
    create_incident_enabled = true
    grouping {
      enabled                 = true
      lookback_duration       = each.value.lookback_duration
      reopen_closed_incidents = false
      entity_matching_method  = "AllEntities"
    }
  }

  dynamic "entity_mapping" {
    for_each = lookup(each.value, "entity_mappings", [])
    content {
      entity_type = entity_mapping.value.entity_type
      field_mapping {
        identifier  = entity_mapping.value.identifier
        column_name = entity_mapping.value.column_name
      }
    }
  }

  depends_on = [
    azurerm_sentinel_log_analytics_workspace_onboarding.this,
    azurerm_monitor_aad_diagnostic_setting.entra_logs
  ]
}
