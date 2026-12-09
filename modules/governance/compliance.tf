resource "azurerm_management_group_policy_assignment" "compliance_global" {
  for_each = data.azurerm_policy_set_definition.compliance_global

  name                 = "audit-${each.key}"
  display_name         = each.value.display_name
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = each.value.id
  location             = var.location

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_management_group_policy_exemption" "exempt_sandbox_global" {
  for_each = azurerm_management_group_policy_assignment.compliance_global

  name                 = "exempt-sbx-${each.key}"
  display_name         = "Exempt Sandbox from ${each.value.display_name}"
  management_group_id  = azurerm_management_group.sandbox.id
  policy_assignment_id = each.value.id
  exemption_category   = "Waiver"
}

resource "azurerm_management_group_policy_assignment" "compliance_lz" {
  for_each = data.azurerm_policy_set_definition.compliance_lz

  name                 = "audit-lz-${each.key}"
  display_name         = each.value.display_name
  management_group_id  = azurerm_management_group.landing_zones.id
  policy_definition_id = each.value.id
  location             = var.location

  identity {
    type = "SystemAssigned"
  }
}
