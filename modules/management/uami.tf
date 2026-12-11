resource "azurerm_user_assigned_identity" "policy_remediation" {
  name                = "id-alz-policy-remediation"
  resource_group_name = azurerm_resource_group.secops.name
  location            = var.location
}
