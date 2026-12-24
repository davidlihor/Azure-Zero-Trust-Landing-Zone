resource "azurerm_container_registry" "acr" {
  name                = module.naming.container_registry.name
  resource_group_name = azurerm_resource_group.secops.name
  location            = var.location
  sku                 = "Premium"

  public_network_access_enabled = false
  network_rule_bypass_option    = "AzureServices"
  admin_enabled                 = false
  anonymous_pull_enabled        = false

  quarantine_policy_enabled = true
  export_policy_enabled     = false
  retention_policy_in_days  = 30

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.acr.id]
  }

  encryption {
    key_vault_key_id   = azurerm_key_vault_key.acr_cmk.versionless_id
    identity_client_id = azurerm_user_assigned_identity.acr.client_id
  }

  tags       = local.common_tags
  depends_on = [azurerm_role_assignment.acr_kv_crypto_user]
}

resource "azurerm_private_endpoint" "acr" {
  name                = "pe-${azurerm_container_registry.acr.name}"
  location            = var.location
  resource_group_name = azurerm_resource_group.secops.name
  subnet_id           = module.vnet_mgmt.subnets["pe"].resource_id

  private_service_connection {
    name                           = "psc-${azurerm_container_registry.acr.name}"
    private_connection_resource_id = azurerm_container_registry.acr.id
    is_manual_connection           = false
    subresource_names              = ["registry"]
  }

  private_dns_zone_group {
    name                 = "acr-dns-zone-group"
    private_dns_zone_ids = [var.private_dns_zone_ids["privatelink.azurecr.io"]]
  }
}
