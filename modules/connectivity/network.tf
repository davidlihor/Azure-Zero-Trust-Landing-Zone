module "dns_vnet" {
  source  = "Azure/avm-res-network-virtualnetwork/azurerm"
  version = "~> 0.23"

  name          = "vnet-dns-${var.environment}-${var.region_short}-${var.instance}"
  location      = var.location
  parent_id     = azurerm_resource_group.connectivity.id
  address_space = var.dns_vnet_address_space

  subnets = {
    inbound = {
      name             = "snet-dns-inbound-${var.environment}-${var.region_short}-${var.instance}"
      address_prefixes = [cidrsubnet(var.dns_vnet_address_space[0], 4, 0)]
      delegations = [{
        name = "Microsoft.Network.dnsResolvers"
        service_delegation = {
          name    = "Microsoft.Network/dnsResolvers"
          actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
        }
      }]
    }
    outbound = {
      name             = "snet-dns-outbound-${var.environment}-${var.region_short}-${var.instance}"
      address_prefixes = [cidrsubnet(var.dns_vnet_address_space[0], 4, 1)]
      delegations = [{
        name = "Microsoft.Network.dnsResolvers"
        service_delegation = {
          name    = "Microsoft.Network/dnsResolvers"
          actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
        }
      }]
    }
  }

  enable_telemetry = false
  tags             = local.common_tags
}

resource "azurerm_virtual_hub_connection" "dns_shared" {
  name                      = "vhc-dns-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  virtual_hub_id            = azurerm_virtual_hub.this.id
  remote_virtual_network_id = module.dns_vnet.resource_id
}
