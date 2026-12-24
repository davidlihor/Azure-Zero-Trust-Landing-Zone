resource "azuread_group_role_management_policy" "this" {
  for_each = var.pim_policies

  group_id = azuread_group.this[each.key].object_id
  role_id  = "member"

  eligible_assignment_rules {
    expiration_required = false
  }

  activation_rules {
    maximum_duration                   = each.value.duration
    require_multifactor_authentication = true
    require_justification              = true
    require_approval                   = true

    approval_stage {
      dynamic "primary_approver" {
        for_each = each.value.approvers
        content {
          type      = primary_approver.value.type
          object_id = primary_approver.value.object_id
        }
      }
    }
  }

  notification_rules {
    eligible_activations {
      admin_notifications {
        notification_level = "Critical"
        default_recipients = false
      }
      approver_notifications {
        notification_level = "All"
        default_recipients = true
      }
      assignee_notifications {
        notification_level = "All"
        default_recipients = true
      }
    }
  }
}

resource "azuread_privileged_access_group_eligibility_schedule" "this" {
  for_each = length(var.pim_policies) > 0 ? var.pim_eligible_members : {}

  group_id             = azuread_group.this[each.value.group_key].object_id
  principal_id         = each.value.principal_id
  assignment_type      = "member"
  permanent_assignment = true
  justification        = "Eligible group membership managed by Terraform"

  depends_on = [azuread_group_role_management_policy.this]
}

resource "azuread_directory_role_eligibility_schedule_request" "this" {
  for_each = var.entra_pim_eligible_members

  role_definition_id = azuread_directory_role.this[each.value.role_name].template_id
  principal_id       = each.value.principal_id
  directory_scope_id = "/"
  justification      = "Permanent eligible Entra admin managed by Terraform"
}
