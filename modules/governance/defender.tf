resource "azurerm_management_group_policy_assignment" "defender" {
  for_each = local.defender_policies

  name                 = each.value.name
  display_name         = each.value.display_name
  policy_definition_id = data.azurerm_policy_definition.defender[each.key].id
  management_group_id  = azurerm_management_group.root.id
  location             = var.location
  parameters           = each.value.parameters

  identity {
    type         = "UserAssigned"
    identity_ids = [var.uami_policy_remediation_id]
  }
}

resource "azurerm_management_group_policy_remediation" "defender" {
  for_each = local.defender_policies

  name                 = "rem-${each.value.name}"
  management_group_id  = azurerm_management_group.root.id
  policy_assignment_id = azurerm_management_group_policy_assignment.defender[each.key].id

  depends_on = [azurerm_role_assignment.policy_uami]
}
