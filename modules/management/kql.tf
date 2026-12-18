locals {
  sentinel_alert_rules = {
    role_assignment_audit = {
      name              = "detect-privileged-role-assignment"
      display_name      = "Azure RBAC Role Assignment Created or Updated"
      description       = "Alerts when a new role assignment is created or modified in the subscription."
      severity          = "Medium"
      tactics           = ["Persistence", "PrivilegeEscalation"]
      query_frequency   = "PT15M"
      query_period      = "PT1H"
      lookback_duration = "PT5H"
      query             = <<-QUERY
        AzureActivity
        | where OperationNameValue =~ "Microsoft.Authorization/roleAssignments/write"
        | extend RequestBody = tostring(parse_json(Properties).requestbody)
        | extend ResponseBody = tostring(parse_json(Properties).responseBody)
        | extend CombinedPayload = strcat(RequestBody, " ", ResponseBody)
        | summarize 
            TimeGenerated = max(TimeGenerated),
            Statuses = make_set(ActivityStatusValue),
            Payload = max(CombinedPayload)
            by CorrelationId, Caller, CallerIpAddress, ResourceGroup, _ResourceId
        | where Statuses has "Success"
        | where Payload has_any (
            "8e3af657-a8ff-443c-a75c-2fe8c4bcb635", // Owner
            "b24988ac-6180-42a0-ab88-20f7382dd24c", // Contributor
            "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9", // User Access Administrator
            "00482a5a-887f-4fb3-b363-3b7fe8e74483", // Key Vault Administrator
            "4d97b98b-1d4f-4787-a291-c67834d212e7"  // Network Contributor
          )
        | project TimeGenerated, Caller, CallerIpAddress, ResourceGroup, _ResourceId, CorrelationId, Payload
      QUERY
    }

    break_glass_signin = {
      name              = "detect-break-glass-account-signin"
      display_name      = "Break-Glass Account Sign-In Detected"
      description       = "Critical alert when an emergency access (break-glass) account signs in to Entra ID."
      severity          = "High"
      tactics           = ["InitialAccess", "PrivilegeEscalation"]
      query_frequency   = "PT5M"
      query_period      = "PT15M"
      lookback_duration = "PT1H"
      query             = <<-QUERY
        SigninLogs
        | where UserId in~ (dynamic(${jsonencode(var.break_glass_user_ids)}))
          or UserPrincipalName contains "breakglass"
          or UserPrincipalName contains "emergency"
          or UserPrincipalName startswith "bg-"
        | extend LoginStatus = iff(ResultType == "0", "Success", strcat("Failed (", ResultType, "): ", ResultDescription))
        | project TimeGenerated, LoginStatus, UserPrincipalName, UserId, AppDisplayName, IPAddress, Location, CorrelationId
      QUERY
    }

    global_admin_root_elevation = {
      name              = "detect-global-admin-root-elevation"
      display_name      = "Global Admin Elevated to Azure Root Scope"
      description       = "Alerts when a Global Administrator enables or disables User Access Administrator access at the tenant root scope (/)."
      severity          = "High"
      tactics           = ["PrivilegeEscalation"]
      query_frequency   = "PT15M"
      query_period      = "PT1H"
      lookback_duration = "PT5H"
      query             = <<-QUERY
        AuditLogs
        | where Category == "AzureRBACRoleManagementElevateAccess"
           or OperationName has "User Access Administrator"
        | where Result == "success"
        | extend Initiator = coalesce(tostring(InitiatedBy.user.userPrincipalName), tostring(InitiatedBy.app.displayName))
        | project TimeGenerated, Category, OperationName, Initiator, CorrelationId
      QUERY
    }

    conditional_access_modified = {
      name              = "detect-conditional-access-policy-change"
      display_name      = "Conditional Access Policy Modified or Deleted"
      description       = "Alerts when a Conditional Access policy is updated or deleted in Entra ID."
      severity          = "High"
      tactics           = ["DefenseEvasion"]
      query_frequency   = "PT15M"
      query_period      = "PT1H"
      lookback_duration = "PT5H"
      query             = <<-QUERY
        AuditLogs
        | where Category == "Policy"
        | where OperationName has_any (
            "Update policy",
            "Delete policy",
            "Update conditional access policy",
            "Delete conditional access policy"
          )
        | where Result == "success"
        | extend
            Initiator = coalesce(tostring(InitiatedBy.user.userPrincipalName), tostring(InitiatedBy.app.displayName)),
            PolicyName = tostring(TargetResources[0].displayName)
        | project TimeGenerated, OperationName, Initiator, PolicyName, CorrelationId
      QUERY
    }
  }
}
