data "azurerm_client_config" "current" {}

data "azurerm_management_group" "root" {
  name = data.azurerm_client_config.current.tenant_id
}

data "azurerm_policy_definition" "allowed_locations" {
  name = "e56962a6-4747-49cd-b67b-bf8b01975c4c"
}

data "azurerm_policy_definition" "allowed_locations_rg" {
  name = "e765b5de-1225-4ba3-bd56-1ac6695af988"
}

data "azurerm_policy_definition" "require_tag_rg" {
  name = "96670d01-0a4d-4649-9c89-2d3abc0a5025"
}

data "azurerm_policy_definition" "require_https_storage" {
  name = "404c3081-a854-4457-ae30-26a93ef643f9"
}

data "azurerm_policy_definition" "deny_public_ip" {
  name = "83a86a26-fd1f-447c-b59d-e51f44264114"
}

data "azurerm_policy_definition" "not_allowed_resource_types" {
  name = "6c112d4e-5bc7-47ae-a041-ea2d9dccd749"
}

data "azurerm_policy_set_definition" "compliance_global" {
  for_each = {
    iso-27001-2022 = "5e4ff661-23bf-42fa-8e3a-309a55091cc7" # ISO/IEC 27001:2022
    eu-gdpr        = "7326812a-86a4-40c8-af7c-8945de9c4913" # EU GDPR 2016/679
    cis-v3         = "470a962c-86a0-433b-803a-3c176b5ce79c" # CIS Azure Foundations v3.0.0
  }

  name = each.value
}

data "azurerm_policy_set_definition" "compliance_lz" {
  for_each = {
    eu-nis2 = "42346945-b531-41d8-9e46-f95057672e88" # EU 2022/2555 (NIS2)
    pci-dss = "a06d5deb-24aa-4991-9d58-fa7563154e31" # PCI DSS v4.0.1
  }

  name = each.value
}

data "azurerm_policy_definition" "activity_logs_law" {
  name = "2465583e-4e78-4c15-b6be-a36cbc7c8b0f" # Configure Azure Activity logs to stream to specified Log Analytics workspace
}

data "azurerm_policy_set_definition" "all_logs_law" {
  name = "0884adba-2312-4468-abeb-5422caed1038" # Enable allLogs category group resource logging for supported resources to Log Analytics
}

data "azurerm_policy_definition" "deny_public_storage" {
  name = "b2982f36-99f2-4db5-8eff-283140c09693" # Storage accounts should disable public network access
}

data "azurerm_policy_definition" "deny_public_kv" {
  name = "405c5871-3e91-4644-8a63-58e19d68ff5b" # Azure Key Vault should disable public network access
}

data "azurerm_policy_definition" "deny_shared_key_storage" {
  name = "8c6a50c6-9ffd-4ae7-986f-5fa6111f9a54" # Storage accounts should prevent shared key access
}

data "azurerm_policy_set_definition" "ama" {
  for_each = local.ama_policy_sets
  name     = each.value.guid
}

data "azurerm_policy_definition" "dce" {
  for_each = local.dce_policies
  name     = each.value.guid
}

data "azurerm_policy_definition" "defender" {
  for_each = local.defender_policies
  name     = each.value.guid
}
