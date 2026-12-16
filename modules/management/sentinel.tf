resource "azurerm_sentinel_log_analytics_workspace_onboarding" "this" {
  workspace_id                 = module.azurerm_log_analytics_workspace.resource_id
  customer_managed_key_enabled = var.sentinel_customer_managed_key_enabled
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

resource "azurerm_sentinel_alert_rule_scheduled" "role_assignment_audit" {
  name                       = "detect-privileged-role-assignment"
  log_analytics_workspace_id = module.azurerm_log_analytics_workspace.resource_id
  display_name               = "Azure RBAC Role Assignment Created or Updated"
  description                = "Alerts when a new role assignment is created or modified in the subscription."
  severity                   = "Medium"
  tactics                    = ["Persistence", "PrivilegeEscalation"]
  enabled                    = true

  query = <<-QUERY
    AzureActivity
    | where OperationNameValue =~ "Microsoft.Authorization/roleAssignments/write"
    | extend RequestBody = tostring(parse_json(Properties).requestbody)
    | extend ResponseBody = tostring(parse_json(Properties).responseBody)
    | extend CombinedPayload = strcat(RequestBody, " ", ResponseBody)
    | summarize 
        TimeGenerated = max(TimeGenerated),
        Statuses = make_set(ActivityStatusValue),
        Payload = max(CombinedPayload)
        by CorrelationId, Caller, CallerIpAddress, ResourceGroup, _ResourceId
    | where Statuses has "Success"
    | where Payload has_any (
        "8e3af657-a8ff-443c-a75c-2fe8c4bcb635", // Owner
        "b24988ac-6180-42a0-ab88-20f7382dd24c", // Contributor
        "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9", // User Access Administrator
        "00482a5a-887f-4fb3-b363-3b7fe8e74483", // Key Vault Administrator
        "4d97b98b-1d4f-4787-a291-c67834d212e7"  // Network Contributor
      )
    | project TimeGenerated, Caller, CallerIpAddress, ResourceGroup, _ResourceId, CorrelationId, Payload
  QUERY

  query_frequency   = "PT15M"
  query_period      = "PT1H"
  trigger_operator  = "GreaterThan"
  trigger_threshold = 0

  incident {
    create_incident_enabled = true
    grouping {
      enabled                 = true
      lookback_duration       = "PT5H"
      reopen_closed_incidents = false
      entity_matching_method  = "AllEntities"
    }
  }

  depends_on = [azurerm_sentinel_log_analytics_workspace_onboarding.this]
}
