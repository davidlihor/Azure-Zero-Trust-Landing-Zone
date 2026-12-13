resource "azurerm_user_assigned_identity" "app" {
  name                = module.naming.user_assigned_identity.name
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.common_tags
}
