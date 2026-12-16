resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "deny-non-eu-locations"
  display_name         = "Allowed locations (EU only)"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

resource "azurerm_management_group_policy_assignment" "allowed_locations_rg" {
  name                 = "deny-non-eu-rg-loc"
  display_name         = "Allowed locations for resource groups (EU only)"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations_rg.id

  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}

resource "azurerm_management_group_policy_assignment" "require_tag_environment" {
  name                 = "require-env-tag-rg"
  display_name         = "Require environment tag on resource groups"
  management_group_id  = azurerm_management_group.landing_zones.id
  policy_definition_id = data.azurerm_policy_definition.require_tag_rg.id

  parameters = jsonencode({
    tagName = {
      value = "environment"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "require_https_storage" {
  name                 = "deny-http-storage"
  display_name         = "Secure transfer to storage accounts should be enabled"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = data.azurerm_policy_definition.require_https_storage.id

  parameters = jsonencode({
    effect = {
      value = "Deny"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "deny_public_ip" {
  name                 = "deny-public-ip-alz"
  display_name         = "Network interfaces should not have public IPs"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = data.azurerm_policy_definition.deny_public_ip.id
}

resource "azurerm_management_group_policy_exemption" "exempt_pip" {
  for_each = local.pip_exempt_management_groups

  name                 = each.value.name
  display_name         = each.value.display_name
  management_group_id  = each.value.mg_id
  policy_assignment_id = azurerm_management_group_policy_assignment.deny_public_ip.id
  exemption_category   = "Waiver"
}

resource "azurerm_management_group_policy_assignment" "deny_vnet_peering_sandbox" {
  name                 = "deny-peering-sandbox"
  display_name         = "Deny virtual network peering in Sandbox"
  management_group_id  = azurerm_management_group.sandbox.id
  policy_definition_id = data.azurerm_policy_definition.not_allowed_resource_types.id

  parameters = jsonencode({
    listOfResourceTypesNotAllowed = {
      value = [
        "Microsoft.Network/virtualNetworks/virtualNetworkPeerings"
      ]
    }
  })
}

resource "azurerm_management_group_policy_assignment" "activity_logs" {
  name                 = "deploy-activity-logs-law"
  display_name         = "Deploy Activity Logs to Central LAW"
  policy_definition_id = data.azurerm_policy_definition.activity_logs_law.id
  management_group_id  = azurerm_management_group.root.id
  location             = var.location

  identity {
    type         = "UserAssigned"
    identity_ids = [var.uami_policy_remediation_id]
  }

  parameters = jsonencode({
    logAnalytics = {
      value = var.log_analytics_workspace_id
    }
  })
}

resource "azurerm_management_group_policy_assignment" "resource_logs" {
  name                 = "deploy-resource-logs-law"
  display_name         = "Deploy Resource Diagnostic Settings to Central LAW"
  policy_definition_id = data.azurerm_policy_set_definition.all_logs_law.id
  management_group_id  = azurerm_management_group.root.id
  location             = var.location

  identity {
    type         = "UserAssigned"
    identity_ids = [var.uami_policy_remediation_id]
  }

  parameters = jsonencode({
    logAnalytics = {
      value = var.log_analytics_workspace_id
    }
  })
}

resource "azurerm_role_assignment" "policy_uami" {
  for_each             = local.policy_uami_roles
  scope                = azurerm_management_group.root.id
  role_definition_name = each.value
  principal_id         = var.uami_policy_remediation_principal_id
}

resource "azurerm_management_group_policy_remediation" "activity_logs" {
  name                 = "rem-activity-logs-law"
  management_group_id  = azurerm_management_group.root.id
  policy_assignment_id = azurerm_management_group_policy_assignment.activity_logs.id

  depends_on = [azurerm_role_assignment.policy_uami]
}

resource "azurerm_management_group_policy_assignment" "ama" {
  for_each = local.ama_policy_sets

  name                 = each.value.name
  display_name         = each.value.display_name
  policy_definition_id = data.azurerm_policy_set_definition.ama[each.key].id
  management_group_id  = azurerm_management_group.landing_zones.id
  location             = var.location

  identity {
    type         = "UserAssigned"
    identity_ids = [var.uami_policy_remediation_id]
  }

  parameters = jsonencode({
    (each.value.param_name) = {
      value = each.value.dcr_id
    }
  })
}

resource "azurerm_management_group_policy_assignment" "dce" {
  for_each = local.dce_policies

  name                 = each.value.name
  display_name         = each.value.display_name
  policy_definition_id = data.azurerm_policy_definition.dce[each.key].id
  management_group_id  = azurerm_management_group.landing_zones.id
  location             = var.location

  identity {
    type         = "UserAssigned"
    identity_ids = [var.uami_policy_remediation_id]
  }

  parameters = jsonencode({
    dcrResourceId = {
      value = var.dce_id
    }
    resourceType = {
      value = "Microsoft.Insights/dataCollectionEndpoints"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "deny_public_storage" {
  name                 = "deny-public-storage-corp"
  display_name         = "Storage accounts should disable public network access"
  management_group_id  = azurerm_management_group.corp.id
  policy_definition_id = data.azurerm_policy_definition.deny_public_storage.id

  parameters = jsonencode({
    effect = {
      value = "Deny"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "deny_public_kv" {
  name                 = "deny-public-kv-corp"
  display_name         = "Azure Key Vault should disable public network access"
  management_group_id  = azurerm_management_group.corp.id
  policy_definition_id = data.azurerm_policy_definition.deny_public_kv.id

  parameters = jsonencode({
    effect = {
      value = "Deny"
    }
  })
}

resource "azurerm_management_group_policy_assignment" "deny_shared_key_storage" {
  name                 = "deny-shared-key-storage"
  display_name         = "Storage accounts should prevent shared key access"
  management_group_id  = azurerm_management_group.corp.id
  policy_definition_id = data.azurerm_policy_definition.deny_shared_key_storage.id

  parameters = jsonencode({
    effect = {
      value = "Deny"
    }
  })
}
