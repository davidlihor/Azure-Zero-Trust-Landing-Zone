resource "azuread_group_role_management_policy" "this" {
  for_each = var.pim_policies

  group_id = azuread_group.this[each.key].object_id
  role_id  = "member"

  activation_rules {
    maximum_duration                   = "PT4H"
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
}

resource "azuread_privileged_access_group_eligibility_schedule" "this" {
  for_each = length(var.pim_policies) > 0 ? var.pim_eligible_members : {}

  group_id        = azuread_group.this[each.value.group_key].object_id
  principal_id    = each.value.principal_id
  assignment_type = "member"
  duration        = "P365D"
  justification   = "Eligible group membership managed by Terraform"
}
