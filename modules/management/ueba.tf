resource "azapi_resource" "ueba_entity" {
  type      = "Microsoft.SecurityInsights/settings@2025-10-01-preview"
  name      = "EntityAnalytics"
  parent_id = module.azurerm_log_analytics_workspace.resource_id

  body = {
    etag = "*"
    kind = "EntityAnalytics"
    properties = {
      entityProviders = ["AzureActiveDirectory"]
    }
  }

  lifecycle {
    ignore_changes = [body["etag"]]
  }

  depends_on = [azurerm_sentinel_log_analytics_workspace_onboarding.this]
}

resource "azapi_resource" "ueba_source" {
  type      = "Microsoft.SecurityInsights/settings@2025-10-01-preview"
  name      = "Ueba"
  parent_id = module.azurerm_log_analytics_workspace.resource_id

  body = {
    etag = "*"
    kind = "Ueba"
    properties = {
      dataSources = [
        "AuditLogs",
        "AzureActivity",
        "SigninLogs",
        "AADManagedIdentitySignInLogs",
        "AADServicePrincipalSignInLogs"
      ]
    }
  }

  lifecycle {
    ignore_changes = [body["etag"]]
  }

  depends_on = [
    azapi_resource.ueba_entity,
    azurerm_monitor_aad_diagnostic_setting.entra_logs
  ]
}
