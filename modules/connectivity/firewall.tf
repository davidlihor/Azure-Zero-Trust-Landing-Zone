resource "azurerm_firewall_policy" "this" {
  name                = module.naming.firewall_policy.name
  resource_group_name = azurerm_resource_group.connectivity.name
  location            = azurerm_resource_group.connectivity.location
  sku                 = var.firewall_sku_tier

  threat_intelligence_mode = var.threat_intelligence_mode

  dynamic "intrusion_detection" {
    for_each = var.firewall_sku_tier == "Premium" ? [1] : []
    content {
      mode = var.idps_mode
    }
  }

  dynamic "identity" {
    for_each = var.firewall_sku_tier == "Premium" ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = [azurerm_user_assigned_identity.firewall_tls.id]
    }
  }

  dynamic "tls_certificate" {
    for_each = var.firewall_sku_tier == "Premium" && var.tls_certificate_secret_id != null ? [1] : []
    content {
      name                = "firewall-tls-cert"
      key_vault_secret_id = var.tls_certificate_secret_id
    }
  }

  depends_on = [azurerm_role_assignment.kv_secrets_user_firewall]
}

resource "azurerm_firewall" "this" {
  name                = module.naming.firewall.name
  resource_group_name = azurerm_resource_group.connectivity.name
  location            = azurerm_resource_group.connectivity.location
  sku_name            = "AZFW_Hub"
  sku_tier            = var.firewall_sku_tier
  firewall_policy_id  = azurerm_firewall_policy.this.id

  virtual_hub {
    virtual_hub_id  = azurerm_virtual_hub.this.id
    public_ip_count = 1
  }
}

resource "azurerm_virtual_hub_routing_intent" "this" {
  name           = "ri-${replace(module.naming.virtual_hub.name, "vhub-", "")}"
  virtual_hub_id = azurerm_virtual_hub.this.id

  routing_policy {
    name         = "InternetTrafficPolicy"
    destinations = ["Internet"]
    next_hop     = azurerm_firewall.this.id
  }

  routing_policy {
    name         = "PrivateTrafficPolicy"
    destinations = ["PrivateTraffic"]
    next_hop     = azurerm_firewall.this.id
  }
}

resource "azurerm_firewall_policy_rule_collection_group" "outbound" {
  name               = "rcg-outbound-default"
  firewall_policy_id = azurerm_firewall_policy.this.id
  priority           = 100

  network_rule_collection {
    name     = "allow-outbound-web-dns"
    priority = 100
    action   = "Allow"

    rule {
      name                  = "allow-http-https-dns"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["*"]
      destination_ports     = ["53", "80", "443"]
    }
  }
}
