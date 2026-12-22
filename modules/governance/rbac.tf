locals {
  rbac_assignments = {
    platform_admins_contributor = {
      scope                = azurerm_management_group.root.id
      role_definition_name = "Contributor"
      principal_id         = lookup(var.group_object_ids, "platform_admins", null)
    }

    security_admins_sec_admin = {
      scope                = azurerm_management_group.root.id
      role_definition_name = "Security Admin"
      principal_id         = lookup(var.group_object_ids, "security_admins", null)
    }
    security_admins_sentinel = {
      scope                = azurerm_management_group.management.id
      role_definition_name = "Microsoft Sentinel Contributor"
      principal_id         = lookup(var.group_object_ids, "security_admins", null)
    }

    connectivity_admins_network = {
      scope                = azurerm_management_group.connectivity.id
      role_definition_name = "Network Contributor"
      principal_id         = lookup(var.group_object_ids, "connectivity_admins", null)
    }

    identity_admins_contributor = {
      scope                = azurerm_management_group.identity.id
      role_definition_name = "Contributor"
      principal_id         = lookup(var.group_object_ids, "identity_admins", null)
    }
  }
}

resource "azurerm_role_assignment" "rbac" {
  for_each = { for k, v in local.rbac_assignments : k => v if v.principal_id != null && v.principal_id != "" }

  scope                = each.value.scope
  role_definition_name = each.value.role_definition_name
  principal_id         = each.value.principal_id
  principal_type       = "Group"
}
