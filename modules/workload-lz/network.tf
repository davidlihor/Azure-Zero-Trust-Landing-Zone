resource "azurerm_network_security_group" "spoke" {
  name                = module.naming.network_security_group.name
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.common_tags
}

module "spoke_vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.23"

  name          = module.naming.virtual_network.name
  location      = var.location
  parent_id     = azurerm_resource_group.this.id
  address_space = var.address_space

  subnets = {
    for k, v in var.subnets : k => {
      name             = "snet-${k}-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
      address_prefixes = v.address_prefixes
      network_security_group = {
        id = azurerm_network_security_group.spoke.id
      }
    }
  }

  diagnostic_settings = var.log_analytics_workspace_id != null ? {
    to_law = {
      name                  = "diag-vnet-to-law"
      workspace_resource_id = var.log_analytics_workspace_id
    }
  } : {}

  enable_telemetry = false

  tags = local.common_tags
}

resource "azurerm_virtual_hub_connection" "spoke_to_hub" {
  name                      = "vhub-conn-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  virtual_hub_id            = var.virtual_hub_id
  remote_virtual_network_id = module.spoke_vnet.resource_id
  internet_security_enabled = true
}
