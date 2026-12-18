resource "azurerm_private_dns_zone" "this" {
  for_each            = var.private_dns_zones
  name                = each.value
  resource_group_name = azurerm_resource_group.connectivity.name
  tags                = local.common_tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns_shared" {
  for_each              = azurerm_private_dns_zone.this
  
  name                  = "link-dns-shared-${each.key}"
  private_dns_zone_id   = each.value.id
  virtual_network_id    = module.dns_vnet.resource_id
  registration_enabled  = false
  tags                  = local.common_tags
}
