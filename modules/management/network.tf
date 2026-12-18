module "vnet_mgmt" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.23"

  name          = module.naming.virtual_network.name
  location      = var.location
  parent_id     = azurerm_resource_group.secops.id
  address_space = var.address_space
  dns_servers   = length(var.dns_servers) > 0 ? { dns_servers = var.dns_servers } : null

  subnets = {
    for k, v in var.subnets : k => {
      name                              = module.subnet_naming[k].subnet.name
      address_prefixes                  = v.address_prefixes
      private_endpoint_network_policies = k == "pe" ? "Enabled" : "Disabled"

      network_security_group = {
        id = azurerm_network_security_group.mgmt_subnets[k].id
      }
    }
  }

  enable_telemetry = false
  tags             = local.common_tags
}

resource "azurerm_network_security_group" "mgmt_subnets" {
  for_each = var.subnets

  name                = module.subnet_naming[each.key].network_security_group.name
  location            = var.location
  resource_group_name = azurerm_resource_group.secops.name
  tags                = local.common_tags
}

resource "azurerm_virtual_hub_connection" "mgmt_to_hub" {
  count = local.enable_vhub_conn ? 1 : 0

  name                      = "vhub-conn-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  virtual_hub_id            = var.virtual_hub_id
  remote_virtual_network_id = module.vnet_mgmt.resource_id
  internet_security_enabled = true
}
