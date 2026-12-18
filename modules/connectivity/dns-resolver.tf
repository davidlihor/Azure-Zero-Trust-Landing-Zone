resource "azurerm_private_dns_resolver" "this" {
  name                = "dnspr-${var.environment}-${var.region_short}-${var.instance}"
  resource_group_name = azurerm_resource_group.connectivity.name
  location            = var.location
  virtual_network_id  = module.dns_vnet.resource_id
  tags                = local.common_tags
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "this" {
  name                    = "in-${var.environment}-${var.region_short}-${var.instance}"
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  location                = var.location
  tags                    = local.common_tags

  ip_configurations {
    private_ip_allocation_method = "Dynamic"
    subnet_id                    = module.dns_vnet.subnets["inbound"].resource_id
  }
}

resource "azurerm_private_dns_resolver_outbound_endpoint" "this" {
  name                    = "out-${var.environment}-${var.region_short}-${var.instance}"
  private_dns_resolver_id = azurerm_private_dns_resolver.this.id
  location                = var.location
  subnet_id               = module.dns_vnet.subnets["outbound"].resource_id
  tags                    = local.common_tags
}

resource "azurerm_private_dns_resolver_dns_forwarding_ruleset" "this" {
  name                                       = "dnsfrs-${var.environment}-${var.region_short}-${var.instance}"
  resource_group_name                        = azurerm_resource_group.connectivity.name
  location                                   = var.location
  private_dns_resolver_outbound_endpoint_ids = [azurerm_private_dns_resolver_outbound_endpoint.this.id]
  tags                                       = local.common_tags
}

resource "azurerm_private_dns_resolver_virtual_network_link" "dns_vnet" {
  name                      = "link-dns-vnet"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.this.id
  virtual_network_id        = module.dns_vnet.resource_id
}

resource "azurerm_private_dns_resolver_forwarding_rule" "entra_ds" {
  count = var.entra_ds_domain_name != "" && length(var.entra_ds_dns_ips) > 0 ? 1 : 0

  name                      = "rule-entra-ds"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.this.id
  domain_name               = endswith(var.entra_ds_domain_name, ".") ? var.entra_ds_domain_name : "${var.entra_ds_domain_name}."
  enabled                   = true

  dynamic "target_dns_servers" {
    for_each = var.entra_ds_dns_ips
    content {
      ip_address = target_dns_servers.value
      port       = 53
    }
  }
}
