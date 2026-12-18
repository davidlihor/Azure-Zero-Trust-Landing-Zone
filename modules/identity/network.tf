module "spoke_vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.23"

  name          = module.naming.virtual_network.name
  location      = var.location
  parent_id     = azurerm_resource_group.identity.id
  address_space = var.address_space
  dns_servers   = length(var.dns_servers) > 0 ? { dns_servers = var.dns_servers } : null

  subnets = {
    for k, v in var.subnets : k => {
      name             = "snet-${k}-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
      address_prefixes = v.address_prefixes
      network_security_group = k == "adds" ? {
        id = azurerm_network_security_group.adds.id
      } : null
    }
  }

  enable_telemetry = false
  tags             = local.common_tags
}

resource "azurerm_virtual_hub_connection" "this" {
  count = local.enable_vhub_conn ? 1 : 0
  
  name                      = "vhc-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  virtual_hub_id            = var.virtual_hub_id
  remote_virtual_network_id = module.spoke_vnet.resource_id
}

resource "azurerm_network_security_group" "adds" {
  name                = "nsg-adds-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  location            = var.location
  resource_group_name = azurerm_resource_group.identity.name
  tags                = local.common_tags

  security_rule {
    name                       = "AllowPSRemoting"
    priority                   = 301
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5986"
    source_address_prefix      = "AzureActiveDirectoryDomainServices"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowRD"
    priority                   = 201
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "CorpNetSaw"
    destination_address_prefix = "*"
  }
}
