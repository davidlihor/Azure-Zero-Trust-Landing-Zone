output "log_analytics_workspace_id" {
  value = module.azurerm_log_analytics_workspace.resource_id
}

output "log_analytics_workspace_name" {
  value = module.azurerm_log_analytics_workspace.name
}

output "resource_group_id" {
  value = azurerm_resource_group.secops.id
}

output "resource_group_name" {
  value = azurerm_resource_group.secops.name
}

output "sentinel_onboarding_id" {
  value = azurerm_sentinel_log_analytics_workspace_onboarding.this.id
}

output "uami_policy_remediation_id" {
  value = azurerm_user_assigned_identity.policy_remediation.id
}

output "uami_policy_remediation_principal_id" {
  value = azurerm_user_assigned_identity.policy_remediation.principal_id
}

output "dce_id" {
  value = azurerm_monitor_data_collection_endpoint.this.id
}

output "dcr_linux_id" {
  value = azurerm_monitor_data_collection_rule.linux.id
}

output "dcr_windows_id" {
  value = azurerm_monitor_data_collection_rule.windows.id
}

output "resource_guard_id" {
  value = azurerm_data_protection_resource_guard.this.id
}

output "acr_id" {
  value = azurerm_container_registry.acr.id
}
