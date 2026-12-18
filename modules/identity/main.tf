resource "azurerm_resource_group" "identity" {
  name     = module.naming.resource_group.name
  location = var.location
  tags     = local.common_tags
}
