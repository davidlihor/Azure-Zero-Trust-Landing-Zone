data "azurerm_subscription" "current" {}

data "azurerm_client_config" "current" {}

data "azuread_service_principal" "msgraph" {
  client_id = "00000003-0000-0000-c000-000000000000"
}

data "azuread_service_principal" "sentinel" {
  display_name = "Azure Security Insights"
  depends_on   = [azurerm_sentinel_log_analytics_workspace_onboarding.this]
}
