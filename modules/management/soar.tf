resource "azapi_resource" "sentinel_connection" {
  type                      = "Microsoft.Web/connections@2016-06-01"
  name                      = "apic-sentinel-${var.environment}-${var.region_short}"
  location                  = azurerm_resource_group.secops.location
  parent_id                 = azurerm_resource_group.secops.id
  schema_validation_enabled = false

  body = {
    properties = {
      displayName = "Microsoft Sentinel Managed Identity"
      api = {
        id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/providers/Microsoft.Web/locations/${azurerm_resource_group.secops.location}/managedApis/azuresentinel"
      }
      parameterValueType         = "Alternative"
      alternativeParameterValues = {}
      customParameterValues      = {}

    }
  }

  tags = local.common_tags
}

resource "azurerm_logic_app_workflow" "incident_triage" {
  name                = "playbook-sentinel-triage-${var.environment}-${var.region_short}"
  location            = azurerm_resource_group.secops.location
  resource_group_name = azurerm_resource_group.secops.name

  identity {
    type = "SystemAssigned"
  }

  workflow_parameters = {
    "$connections" = jsonencode({
      defaultValue = {}
      type         = "Object"
    })
  }

  parameters = {
    "$connections" = jsonencode({
      azuresentinel = {
        connectionId   = azapi_resource.sentinel_connection.id
        connectionName = azapi_resource.sentinel_connection.name
        id             = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/providers/Microsoft.Web/locations/${azurerm_resource_group.secops.location}/managedApis/azuresentinel"
        connectionProperties = {
          authentication = {
            type = "ManagedServiceIdentity"
          }
        }
      }
    })
  }

  tags = local.common_tags
}

resource "azurerm_logic_app_trigger_custom" "sentinel_incident_trigger" {
  name         = "Microsoft_Sentinel_incident"
  logic_app_id = azurerm_logic_app_workflow.incident_triage.id

  body = jsonencode({
    type = "ApiConnectionWebhook"
    inputs = {
      host = {
        connection = {
          name = "@parameters('$connections')['azuresentinel']['connectionId']"
        }
      }
      body = {
        callback_url = "@{listCallbackUrl()}"
      }
      path = "/incident-creation"
    }
  })
}

resource "azurerm_logic_app_action_custom" "add_triage_comment" {
  name         = "Add_comment_to_incident"
  logic_app_id = azurerm_logic_app_workflow.incident_triage.id

  body = jsonencode({
    type     = "ApiConnection"
    runAfter = {}
    inputs = {
      host = {
        connection = {
          name = "@parameters('$connections')['azuresentinel']['connectionId']"
        }
      }
      method = "post"
      path   = "/Incidents/Comment"
      body = {
        incidentArmId = "@triggerBody()?['object']?['id']"
        message       = "<p><strong>[SOAR Automated Triage]</strong> High-severity incident detected and tagged automatically via Terraform SOAR Playbook.</p>"
      }
    }
  })

  depends_on = [azurerm_logic_app_trigger_custom.sentinel_incident_trigger]
}

resource "azurerm_logic_app_action_custom" "send_soc_email" {
  name         = "Send_SOC_Email_Notification"
  logic_app_id = azurerm_logic_app_workflow.incident_triage.id

  body = jsonencode({
    type = "Http"
    runAfter = {
      Add_comment_to_incident = ["Succeeded"]
    }
    inputs = {
      method = "POST"
      uri    = "https://graph.microsoft.com/v1.0/users/${var.soar_sender_email}/sendMail"
      headers = {
        "Content-Type" = "application/json"
      }
      body = {
        message = {
          subject = "[CRITICAL SOC ALERT] @{triggerBody()?['object']?['properties']?['title']}"
          body = {
            contentType = "HTML"
            content = join("", [
              "<p><strong>High-Severity Sentinel Incident</strong></p>",
              "<p><b>Incident:</b> #@{triggerBody()?['object']?['properties']?['incidentNumber']} - @{triggerBody()?['object']?['properties']?['title']}<br/>",
              "<b>Severity:</b> @{triggerBody()?['object']?['properties']?['severity']}<br/>",
              "<b>Tactics:</b> @{join(coalesce(triggerBody()?['object']?['properties']?['tactics'], createArray('None')), ', ')}<br/>",
              "<b>Alerts:</b> @{coalesce(triggerBody()?['object']?['properties']?['additionalData']?['alertsCount'], 0)}</p>",
              "<p><b>Description:</b><br/>@{coalesce(triggerBody()?['object']?['properties']?['description'], 'N/A')}</p>",
              "<p><a href=\"https://security.microsoft.com/incidents/@{triggerBody()?['object']?['properties']?['incidentNumber']}?tid=${data.azurerm_client_config.current.tenant_id}\">Open Incident in Microsoft Defender</a></p>"
            ])
          }
          toRecipients = [
            for email in var.soar_recipient_emails : {
              emailAddress = {
                address = email
              }
            }
          ]
        }
        saveToSentItems = false
      }
      authentication = {
        type     = "ManagedServiceIdentity"
        audience = "https://graph.microsoft.com"
      }
    }
  })

  depends_on = [
    azurerm_logic_app_action_custom.add_triage_comment,
    azuread_app_role_assignment.logic_app_mail_send
  ]
}

resource "azurerm_role_assignment" "sentinel_playbook_operator" {
  scope                = azurerm_resource_group.secops.id
  role_definition_name = "Microsoft Sentinel Automation Contributor"
  principal_id         = data.azuread_service_principal.sentinel.object_id
}

resource "azurerm_role_assignment" "logic_app_sentinel_responder" {
  scope                = azurerm_resource_group.secops.id
  role_definition_name = "Microsoft Sentinel Responder"
  principal_id         = azurerm_logic_app_workflow.incident_triage.identity[0].principal_id
}

resource "azuread_app_role_assignment" "logic_app_mail_send" {
  app_role_id         = data.azuread_service_principal.msgraph.app_role_ids["Mail.Send"]
  principal_object_id = azurerm_logic_app_workflow.incident_triage.identity[0].principal_id
  resource_object_id  = data.azuread_service_principal.msgraph.object_id
}

resource "azurerm_sentinel_automation_rule" "high_severity_triage" {
  name                       = uuidv5("dns", "sentinel-auto-triage-${var.environment}")
  log_analytics_workspace_id = module.azurerm_log_analytics_workspace.resource_id
  display_name               = "Auto-Triage & Trigger SOAR on High Severity Incidents"
  order                      = 1
  enabled                    = true
  triggers_on                = "Incidents"
  triggers_when              = "Created"

  condition_json = jsonencode([
    {
      conditionType = "Property"
      conditionProperties = {
        propertyName   = "IncidentSeverity"
        operator       = "Equals"
        propertyValues = ["High"]
      }
    }
  ])

  action_incident {
    order  = 1
    status = "Active"
    labels = ["AutoTriaged", "SOC-Critical", "SOAR-Triggered"]
  }

  action_playbook {
    order        = 2
    logic_app_id = azurerm_logic_app_workflow.incident_triage.id
  }

  depends_on = [
    azurerm_sentinel_log_analytics_workspace_onboarding.this,
    azurerm_role_assignment.sentinel_playbook_operator,
    azurerm_logic_app_trigger_custom.sentinel_incident_trigger
  ]
}

resource "azurerm_sentinel_automation_rule" "medium_severity_triage" {
  name                       = uuidv5("dns", "sentinel-medium-triage-${var.environment}")
  log_analytics_workspace_id = module.azurerm_log_analytics_workspace.resource_id
  display_name               = "Auto-Triage & Tag Medium Severity Incidents"
  order                      = 2
  enabled                    = true
  triggers_on                = "Incidents"
  triggers_when              = "Created"

  condition_json = jsonencode([
    {
      conditionType = "Property"
      conditionProperties = {
        propertyName   = "IncidentSeverity"
        operator       = "Equals"
        propertyValues = ["Medium"]
      }
    }
  ])

  action_incident {
    order  = 1
    status = "Active"
    labels = ["AutoTriaged", "Audit-Review"]
  }

  depends_on = [
    azurerm_sentinel_log_analytics_workspace_onboarding.this
  ]
}
