module "spoke_vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.23"

  name          = module.naming.virtual_network.name
  location      = var.location
  parent_id     = azurerm_resource_group.this.id
  address_space = var.address_space
  dns_servers   = length(var.dns_servers) > 0 ? { dns_servers = var.dns_servers } : null

  subnets = {
    for k, v in var.subnets : k => {
      name             = "snet-${k}-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
      address_prefixes = v.address_prefixes
      network_security_group = {
        id = azurerm_network_security_group.spoke[k].id
      }
      private_link_service_network_policies_enabled = k == "appgw-pl" ? false : true
    }
  }

  enable_telemetry = false
  tags             = local.common_tags
}

resource "azurerm_virtual_hub_connection" "spoke_to_hub" {
  count = local.enable_vhub_conn ? 1 : 0

  name                      = "vhub-conn-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  virtual_hub_id            = var.virtual_hub_id
  remote_virtual_network_id = module.spoke_vnet.resource_id
  internet_security_enabled = true
}

resource "azurerm_network_security_group" "spoke" {
  for_each = var.subnets

  name                = module.subnet_naming[each.key].network_security_group.name
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.common_tags

  dynamic "security_rule" {
    for_each = each.key == "appgw" ? [1] : []
    content {
      name                       = "AllowGatewayManagerInbound"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "65200-65535"
      source_address_prefix      = "GatewayManager"
      destination_address_prefix = "*"
    }
  }
}
