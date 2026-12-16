resource "azurerm_monitor_private_link_scope" "this" {
  name                  = "ampls-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  resource_group_name   = azurerm_resource_group.secops.name
  ingestion_access_mode = "PrivateOnly"
  query_access_mode     = "PrivateOnly"
  tags                  = local.common_tags
}

resource "azurerm_monitor_private_link_scoped_service" "law" {
  name                = "law-scoped-${var.workload}-${var.environment}"
  resource_group_name = azurerm_resource_group.secops.name
  scope_name          = azurerm_monitor_private_link_scope.this.name
  linked_resource_id  = module.azurerm_log_analytics_workspace.resource_id
}

resource "azurerm_monitor_private_link_scoped_service" "dce" {
  name                = "scoped-dce-${var.workload}-${var.environment}"
  resource_group_name = azurerm_resource_group.secops.name
  scope_name          = azurerm_monitor_private_link_scope.this.name
  linked_resource_id  = azurerm_monitor_data_collection_endpoint.this.id
}

resource "azurerm_private_endpoint" "ampls" {
  count = local.enable_ampls_pe ? 1 : 0

  name                = "pe-ampls-${var.workload}-${var.environment}-${var.region_short}-${var.instance}"
  location            = var.location
  resource_group_name = azurerm_resource_group.secops.name
  subnet_id           = module.vnet_mgmt.subnets["pe"].resource_id
  tags                = local.common_tags

  private_service_connection {
    name                           = "psc-ampls-${var.workload}-${var.environment}"
    private_connection_resource_id = azurerm_monitor_private_link_scope.this.id
    is_manual_connection           = false
    subresource_names              = ["azuremonitor"]
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = local.ampls_dns_zone_ids
  }
}
