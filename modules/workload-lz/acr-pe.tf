resource "azurerm_private_dns_zone" "acr_isolated" {
  count               = local.create_acr_private_endpoint ? 1 : 0
  name                = "privatelink.azurecr.io"
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "acr_isolated" {
  count = local.create_acr_private_endpoint ? 1 : 0

  name                 = "link-acr-${var.workload}"
  private_dns_zone_id  = azurerm_private_dns_zone.acr_isolated[0].id
  virtual_network_id   = module.spoke_vnet.resource_id
  registration_enabled = false
  tags                 = local.common_tags
}

resource "azurerm_private_endpoint" "acr" {
  count               = local.create_acr_private_endpoint ? 1 : 0
  name                = "pe-acr-${var.workload}"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = module.spoke_vnet.subnets["pe"].resource_id
  tags                = local.common_tags

  private_service_connection {
    name                           = "psc-acr-${var.workload}"
    private_connection_resource_id = var.shared_acr_id
    is_manual_connection           = false
    subresource_names              = ["registry"]
  }

  private_dns_zone_group {
    name                 = "acr-dns-zone-group"
    private_dns_zone_ids = [azurerm_private_dns_zone.acr_isolated[0].id]
  }
}
