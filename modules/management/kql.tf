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
        let Roles = dynamic({
            "8e3af657-a8ff-443c-a75c-2fe8c4bcb635": "Owner",
            "b24988ac-6180-42a0-ab88-20f7382dd24c": "Contributor",
            "18d7d88d-d35e-4fb5-a5c3-7773c20a72d9": "User Access Administrator",
            "00482a5a-887f-4fb3-b363-3b7fe8e74483": "Key Vault Administrator",
            "4d97b98b-1d4f-4787-a291-c67834d212e7": "Network Contributor"
        });
        let RawEvents = AzureActivity
            | where OperationNameValue in~ ("Microsoft.Authorization/roleAssignments/write", "Microsoft.Authorization/roleEligibilityScheduleRequests/write", "Microsoft.Authorization/roleAssignmentScheduleRequests/write");
        let PimActiveCorrelations = RawEvents
            | where OperationNameValue =~ "Microsoft.Authorization/roleAssignmentScheduleRequests/write"
            | distinct CorrelationId;
        RawEvents
        | where not(OperationNameValue =~ "Microsoft.Authorization/roleAssignments/write" and CorrelationId in (PimActiveCorrelations))
        | extend Props = parse_json(Properties), Req = parse_json(tostring(parse_json(Properties).requestbody)), Resp = parse_json(tostring(parse_json(Properties).responseBody))
        | summarize 
            TimeGenerated = max(TimeGenerated),
            Statuses = make_set(ActivityStatusValue),
            Payload = strcat_array(make_set(tostring(Properties)), " "),
            ReqP = take_anyif(coalesce(Req.Properties, Req.properties), isnotnull(Req.Properties) or isnotnull(Req.properties)),
            RespP = take_anyif(Resp.properties, isnotnull(Resp.properties))
            by CorrelationId, Caller, CallerIpAddress, _ResourceId
        | where Statuses has "Success" and Payload has_any (bag_keys(Roles))
        | where _ResourceId has "/roleAssignments/" or Payload has '"requestType":"AdminAssign"' or Payload has '\\"RequestType\\":\\"AdminAssign\\"'
        | extend RoleId = tolower(coalesce(
            tostring(split(iff(isnotempty(tostring(RespP.roleDefinitionId)), tostring(RespP.roleDefinitionId), tostring(ReqP.RoleDefinitionId)), "/")[-1]),
            extract(@'(?i)roleDefinitions/([0-9a-f-]{36})', 1, Payload)
        ))
        | extend TargetId = coalesce(
            iff(isnotempty(tostring(RespP.principalId)), tostring(RespP.principalId), tostring(ReqP.PrincipalId)),
            extract(@'(?i)\\?"principalId\\?"\s*:\s*\\?"([0-9a-f-]{36})', 1, Payload)
        )
        | extend PrincipalType = coalesce(
            iff(isnotempty(tostring(RespP.principalType)), tostring(RespP.principalType), tostring(ReqP.PrincipalType)),
            extract(@'(?i)\\?"principalType\\?"\s*:\s*\\?"([^"\\]+)', 1, Payload),
            "Principal"
        )
        | extend TargetUPN = coalesce(
            tostring(RespP.expandedProperties.principal.userPrincipalName),
            extract(@'(?i)\\?"userPrincipalName\\?"\s*:\s*\\?"([^"\\]+)', 1, Payload)
        )
        | extend Exp = coalesce(RespP.scheduleInfo.expiration, ReqP.ScheduleInfo.expiration)
        | extend ExtractedScope = coalesce(
            iff(isnotempty(tostring(RespP.scope)), tostring(RespP.scope), tostring(ReqP.Scope)),
            extract(@'(?i)\\?"scope\\?"\s*:\s*\\?"([^"\\]+)', 1, Payload),
            tostring(split(tolower(_ResourceId), "/providers/microsoft.authorization/")[0])
        )
        | project
            TimeGenerated, Caller, CallerIpAddress,
            TargetUser = iff(isnotempty(TargetUPN), TargetUPN, strcat(PrincipalType, " (", TargetId, ")")),
            TargetId,
            RoleName = tostring(Roles[RoleId]),
            AssignmentType = case(_ResourceId has "/roleAssignments/", "Active (RBAC)", _ResourceId has "/roleEligibilityScheduleRequests/", "PIM Eligible", "PIM Active"),
            Duration = iff(_ResourceId has "/roleAssignments/" or tostring(Exp.type) == "NoExpiration", "Permanent", strcat("Time-Bound (", coalesce(tostring(Exp.endDateTime), tostring(Exp.duration)), ")")),
            Scope = ExtractedScope,
            CorrelationId
      QUERY
      entity_mappings = [
        {
          entity_type = "Account"
          identifier  = "FullName"
          column_name = "Caller"
        },
        {
          entity_type = "IP"
          identifier  = "Address"
          column_name = "CallerIpAddress"
        },
        {
          entity_type = "AzureResource"
          identifier  = "ResourceId"
          column_name = "Scope"
        },
        {
          entity_type = "Account"
          identifier  = "AadUserId"
          column_name = "TargetId"
        }
      ]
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
      entity_mappings = [
        {
          entity_type = "Account"
          identifier  = "FullName"
          column_name = "UserPrincipalName"
        },
        {
          entity_type = "IP"
          identifier  = "Address"
          column_name = "IPAddress"
        }
      ]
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
        | where Category =~ "AzureRBACRoleManagementElevateAccess"
        | where OperationName =~ "User has elevated their access to User Access Administrator for their Azure Resources"
        | where Result =~ "success"
        | extend
            Initiator = coalesce(
                tostring(InitiatedBy.user.userPrincipalName),
                tostring(InitiatedBy.app.displayName),
                tostring(InitiatedBy.app.servicePrincipalId)
            ),
            IPAddress = tostring(InitiatedBy.user.ipAddress)
        | summarize
            TimeGenerated = max(TimeGenerated),
            Initiators = make_set(Initiator),
            IPAddress = take_any(IPAddress),
            LoggedByService = take_any(LoggedByService)
            by CorrelationId, Category, OperationName
        | project
            TimeGenerated,
            Category,
            OperationName,
            Initiator = strcat_array(Initiators, ", "),
            IPAddress,
            LoggedByService,
            CorrelationId
      QUERY
      entity_mappings = [
        {
          entity_type = "Account"
          identifier  = "FullName"
          column_name = "Initiator"
        },
        {
          entity_type = "IP"
          identifier  = "Address"
          column_name = "IPAddress"
        }
      ]
    }

    conditional_access_modified = {
      name              = "detect-conditional-access-policy-change"
      display_name      = "Conditional Access Policy Modified or Deleted"
      description       = "Alerts when a Conditional Access policy or Named Location is added, updated, or deleted in Entra ID."
      severity          = "High"
      tactics           = ["DefenseEvasion"]
      query_frequency   = "PT15M"
      query_period      = "PT1H"
      lookback_duration = "PT5H"
      query             = <<-QUERY
        AuditLogs
        | where Category =~ "Policy"
        | where OperationName has_any (
            "Add conditional access policy",
            "Update conditional access policy",
            "Delete conditional access policy",
            "Add named location",
            "Update named location",
            "Delete named location"
          )
        | where Result =~ "success"
        | extend
            Initiator = coalesce(
                tostring(InitiatedBy.user.userPrincipalName),
                tostring(InitiatedBy.app.displayName),
                tostring(InitiatedBy.app.servicePrincipalId)
            ),
            PolicyName = coalesce(
                tostring(TargetResources[0].displayName),
                tostring(TargetResources[0].id)
            ),
            IPAddress = tostring(InitiatedBy.user.ipAddress)
        | project
            TimeGenerated,
            OperationName,
            Initiator,
            PolicyName,
            IPAddress,
            CorrelationId
      QUERY
      entity_mappings = [
        {
          entity_type = "Account"
          identifier  = "FullName"
          column_name = "Initiator"
        },
        {
          entity_type = "IP"
          identifier  = "Address"
          column_name = "IPAddress"
        }
      ]
    }
  }
}
