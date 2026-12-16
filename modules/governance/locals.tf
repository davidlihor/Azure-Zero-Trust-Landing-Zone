locals {
  common_tags = merge(
    {
      environment = var.environment
      workload    = var.workload
      managed_by  = "terraform"
    },
    var.tags
  )

  subscription_assignments = {
    management   = { sub_id = var.subscriptions.management, mg_id = azurerm_management_group.management.id }
    connectivity = { sub_id = var.subscriptions.connectivity, mg_id = azurerm_management_group.connectivity.id }
    identity     = { sub_id = var.subscriptions.identity, mg_id = azurerm_management_group.identity.id }
    lz_corp      = { sub_id = var.subscriptions.lz_corp, mg_id = azurerm_management_group.corp.id }
    lz_online    = { sub_id = var.subscriptions.lz_online, mg_id = azurerm_management_group.online.id }
    sandbox      = { sub_id = var.subscriptions.sandbox, mg_id = azurerm_management_group.sandbox.id }
  }

  pip_exempt_management_groups = {
    connectivity = {
      name         = "exempt-connectivity-pip"
      display_name = "Exempt Connectivity from Deny Public IP"
      mg_id        = azurerm_management_group.connectivity.id
    }
    online = {
      name         = "exempt-online-pip"
      display_name = "Exempt Online LZ from Deny Public IP"
      mg_id        = azurerm_management_group.online.id
    }
    sandbox = {
      name         = "exempt-sandbox-pip"
      display_name = "Exempt Sandbox from Deny Public IP"
      mg_id        = azurerm_management_group.sandbox.id
    }
  }

  policy_uami_roles = {
    monitoring_contributor      = "Monitoring Contributor"
    log_analytics_contributor   = "Log Analytics Contributor"
    virtual_machine_contributor = "Virtual Machine Contributor"
    arc_machine_admin           = "Azure Connected Machine Resource Administrator"
    security_admin              = "Security Admin"
    contributor                 = "Contributor"
  }

  ama_policy_sets = {
    linux = {
      name         = "deploy-ama-dcr-linux"
      display_name = "Deploy AMA and associate DCR (Linux)"
      guid         = "118f04da-0375-44d1-84e3-0fd9e1849403"
      dcr_id       = var.dcr_linux_id
      param_name   = "dcrResourceId"
    }
    windows = {
      name         = "deploy-ama-dcr-windows"
      display_name = "Deploy AMA and associate DCR (Windows)"
      guid         = "9575b8b7-78ab-4281-b53b-d3c1ace2260b"
      dcr_id       = var.dcr_windows_id
      param_name   = "DcrResourceId"
    }
  }
  
  dce_policies = {
    linux = {
      name         = "deploy-dce-linux"
      display_name = "Associate Linux machines with central DCE (AMPLS)"
      guid         = "2ea82cdd-f2e8-4500-af75-67a2e084ca74"
    }
    windows = {
      name         = "deploy-dce-windows"
      display_name = "Associate Windows VMs with central DCE (AMPLS)"
      guid         = "244efd75-0d92-453c-b9a3-7d73ca36ed52"
    }
  }

  defender_policies = {
    cspm = {
      name         = "deploy-defender-cspm"
      display_name = "Configure Microsoft Defender CSPM"
      guid         = "72f8cee7-2937-403d-84a1-a4e3e57f3c21"
      parameters   = null
    }
    key_vaults = {
      name         = "deploy-defender-kv"
      display_name = "Configure Microsoft Defender for Key Vault"
      guid         = "1f725891-01c0-420a-9059-4fa46cb770b7"
      parameters   = null
    }
    storage_accounts = {
      name         = "deploy-defender-storage"
      display_name = "Configure Microsoft Defender for Storage"
      guid         = "cfdc5972-75b3-4418-8ae1-7f5c36839390"
      parameters = jsonencode({
        isOnUploadMalwareScanningEnabled = {
          value = tostring(var.defender_storage_malware_scanning)
        }
        isSensitiveDataDiscoveryEnabled = {
          value = tostring(var.defender_storage_sensitive_data_discovery)
        }
      })
    }
    resource_manager = {
      name         = "deploy-defender-arm"
      display_name = "Configure Microsoft Defender for Resource Manager"
      guid         = "b7021b2b-08fd-4dc0-9de7-3c6ece09faf9"
      parameters   = null
    }
    containers = {
      name         = "deploy-defender-cont"
      display_name = "Configure Microsoft Defender for Containers"
      guid         = "efd4031d-b232-4595-babf-ae817348e91b"
      parameters   = null
    }
    continuous_export = {
      name         = "deploy-defender-export"
      display_name = "Deploy Continuous Export to Central LAW"
      guid         = "ffb6f416-7bd2-4488-8828-56585fef2be9"
      parameters = jsonencode({
        workspaceResourceId = {
          value = var.log_analytics_workspace_id
        }
        resourceGroupName = {
          value = "rg-defender-export-${var.environment}-${var.location}-001"
        }
        resourceGroupLocation = {
          value = var.location
        }
        exportedDataTypes = {
          value = [
            "Security recommendations",
            "Overall secure score",
            "Secure score controls",
            "Regulatory compliance"
          ]
        }
      })
    }
  }
}
