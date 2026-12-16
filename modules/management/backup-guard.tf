resource "azurerm_data_protection_resource_guard" "this" {
  name                = "rgd-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  resource_group_name = azurerm_resource_group.secops.name
  location            = var.location
  tags                = local.common_tags
}
