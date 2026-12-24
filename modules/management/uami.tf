resource "azurerm_user_assigned_identity" "policy_remediation" {
  name                = "id-alz-policy-remediation"
  resource_group_name = azurerm_resource_group.secops.name
  location            = var.location
}

resource "azurerm_user_assigned_identity" "acr" {
  name                = "id-acr-cmk"
  location            = var.location
  resource_group_name = azurerm_resource_group.secops.name
  tags                = local.common_tags
}
