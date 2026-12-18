resource "azurerm_monitor_data_collection_endpoint" "this" {
  name                          = "dce-${var.workload}-${var.environment}-${var.region_short}"
  resource_group_name           = azurerm_resource_group.secops.name
  location                      = azurerm_resource_group.secops.location
  public_network_access_enabled = false
  tags                          = local.common_tags
}

resource "azurerm_monitor_data_collection_rule" "linux" {
  name                        = "dcr-linux-${var.workload}-${var.environment}-${var.region_short}"
  resource_group_name         = azurerm_resource_group.secops.name
  location                    = azurerm_resource_group.secops.location
  data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.this.id
  kind                        = "Linux"
  tags                        = local.common_tags

  destinations {
    log_analytics {
      workspace_resource_id = module.azurerm_log_analytics_workspace.resource_id
      name                  = "la-destination"
    }
  }

  data_flow {
    streams      = ["Microsoft-Syslog", "Microsoft-Perf"]
    destinations = ["la-destination"]
  }

  data_sources {
    syslog {
      facility_names = ["auth", "authpriv"]
      log_levels     = ["Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
      name           = "datasource-syslog-auth"
      streams        = ["Microsoft-Syslog"]
    }

    syslog {
      facility_names = ["cron", "daemon", "kern", "syslog", "user"]
      log_levels     = ["Warning", "Error", "Critical", "Alert", "Emergency"]
      name           = "datasource-syslog-system"
      streams        = ["Microsoft-Syslog"]
    }

    performance_counter {
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor(*)\\% Processor Time",
        "\\Memory(*)\\Available MBytes",
        "\\Logical Disk(*)\\% Used Space"
      ]
      name = "datasource-perf-linux"
    }
  }
}

resource "azurerm_monitor_data_collection_rule" "windows" {
  name                        = "dcr-windows-${var.workload}-${var.environment}-${var.region_short}"
  resource_group_name         = azurerm_resource_group.secops.name
  location                    = azurerm_resource_group.secops.location
  data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.this.id
  kind                        = "Windows"
  tags                        = local.common_tags

  destinations {
    log_analytics {
      workspace_resource_id = module.azurerm_log_analytics_workspace.resource_id
      name                  = "la-destination"
    }
  }

  data_flow {
    streams      = ["Microsoft-SecurityEvent"]
    destinations = ["la-destination"]
  }

  data_flow {
    streams      = ["Microsoft-Event", "Microsoft-Perf"]
    destinations = ["la-destination"]
  }

  data_sources {
    windows_event_log {
      streams = ["Microsoft-SecurityEvent"]
      x_path_queries = [
        "Security!*[System[(EventID=4624 or EventID=4625 or EventID=4634 or EventID=4648 or EventID=4672 or EventID=4720 or EventID=4722 or EventID=4723 or EventID=4724 or EventID=4725 or EventID=4726 or EventID=4728 or EventID=4732 or EventID=4756 or EventID=4768 or EventID=4769 or EventID=4771 or EventID=4776 or EventID=1102)]]"
      ]
      name = "datasource-security-common"
    }

    windows_event_log {
      streams = ["Microsoft-Event"]
      x_path_queries = [
        "System!*[System[(Level=1 or Level=2 or Level=3)]]",
        "Application!*[System[(Level=1 or Level=2 or Level=3)]]"
      ]
      name = "datasource-eventlog"
    }

    performance_counter {
      streams                       = ["Microsoft-Perf"]
      sampling_frequency_in_seconds = 60
      counter_specifiers = [
        "\\Processor(_Total)\\% Processor Time",
        "\\Memory\\Available MBytes",
        "\\LogicalDisk(_Total)\\% Free Space"
      ]
      name = "datasource-perf-windows"
    }
  }
}
