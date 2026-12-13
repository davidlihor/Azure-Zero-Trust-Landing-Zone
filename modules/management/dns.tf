resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = var.private_dns_zone_ids

  name                 = "link-${module.naming.virtual_network.name}"
  private_dns_zone_id  = each.value
  virtual_network_id   = module.vnet_mgmt.resource_id
  registration_enabled = false
  tags                 = local.common_tags
}
