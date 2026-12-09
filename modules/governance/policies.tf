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
