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
    name     = "allow-dns-internal"
    priority = 100
    action   = "Allow"

    rule {
      name                  = "allow-dns-queries"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["10.100.1.4", "10.101.0.4", "10.101.0.5"]
      destination_ports     = ["53"]
    }
  }

  network_rule_collection {
    name     = "allow-entra-ds"
    priority = 110
    action   = "Allow"

    rule {
      name                  = "allow-workloads-to-adds"
      protocols             = ["TCP", "UDP"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["10.101.0.4", "10.101.0.5"]
      destination_ports     = ["88", "123", "135", "389", "445", "464", "636", "3268", "3269", "49152-65535"]
    }
  }

  network_rule_collection {
    name     = "allow-azure-kms"
    priority = 120
    action   = "Allow"

    rule {
      name                  = "allow-windows-activation"
      protocols             = ["TCP"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["20.118.99.224", "40.83.235.53", "23.102.135.246"]
      destination_ports     = ["1688"]
    }
  }

  network_rule_collection {
    name     = "allow-bastion-management"
    priority = 130
    action   = "Allow"

    rule {
      name                  = "allow-bastion-to-vms"
      protocols             = ["TCP"]
      source_addresses      = ["10.0.0.0/8"]
      destination_addresses = ["10.0.0.0/8"]
      destination_ports     = ["22", "3389"]
    }
  }

  application_rule_collection {
    name     = "allow-outbound-b2b-web"
    priority = 200
    action   = "Allow"

    rule {
      name             = "allow-entra-ds-and-azure-platform"
      source_addresses = ["10.0.0.0/8"]

      protocols {
        type = "Http"
        port = 80
      }
      protocols {
        type = "Https"
        port = 443
      }

      destination_fqdns = [
        "*.microsoftonline.com",
        "*.windows.net",
        "*.azure.com",
        "*.microsoft.com",
        "*.digicert.com",
        "*.verisign.com",
        "*.symantec.com",
        "*.globalsign.com",
        "*.windowsupdate.com",
        "*.ubuntu.com"
      ]
    }

    rule {
      name             = "allow-b2b-partners"
      source_addresses = ["10.0.0.0/8"]

      protocols {
        type = "Https"
        port = 443
      }

      destination_fqdns = [
        "microsoft.com"
      ]
    }
  }
}
