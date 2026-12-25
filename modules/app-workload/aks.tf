resource "azurerm_kubernetes_cluster" "this" {
  name                              = module.naming.kubernetes_cluster.name
  location                          = var.location
  resource_group_name               = azurerm_resource_group.this.name
  dns_prefix                        = "dns-${module.naming.kubernetes_cluster.name}"
  sku_tier                          = "Standard"
  private_cluster_enabled           = true
  oidc_issuer_enabled               = true
  workload_identity_enabled         = true
  local_account_disabled            = true
  role_based_access_control_enabled = true
  tags                              = local.common_tags

  default_node_pool {
    name           = "system"
    vm_size        = "Standard_D2s_v6"
    node_count     = 2
    vnet_subnet_id = var.aks_subnet_id
    os_sku         = "AzureLinux"
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.aks.id]
  }

  kubelet_identity {
    client_id                 = azurerm_user_assigned_identity.kubelet.client_id
    object_id                 = azurerm_user_assigned_identity.kubelet.principal_id
    user_assigned_identity_id = azurerm_user_assigned_identity.kubelet.id
  }

  node_provisioning_profile {
    mode = "Manual"
  }

  network_profile {
    network_plugin     = "azure"
    network_data_plane = "cilium"
    network_policy     = "cilium"
    outbound_type      = "userDefinedRouting"
  }

  azure_active_directory_role_based_access_control {
    azure_rbac_enabled     = true
    admin_group_object_ids = var.aks_admin_group_object_ids
  }

  ingress_application_gateway {
    gateway_id = azurerm_application_gateway.main.id
  }

  depends_on = [
    azurerm_role_assignment.aks_kubelet_mio,
    azurerm_role_assignment.aks_network_contributor
  ]
}

resource "azurerm_user_assigned_identity" "aks" {
  name                = "id-aks-${module.naming.kubernetes_cluster.name}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = local.common_tags
}

resource "azurerm_user_assigned_identity" "kubelet" {
  name                = "id-aks-kubelet-${module.naming.kubernetes_cluster.name}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = local.common_tags
}

resource "azurerm_role_assignment" "aks_kubelet_mio" {
  scope                = azurerm_user_assigned_identity.kubelet.id
  role_definition_name = "Managed Identity Operator"
  principal_id         = azurerm_user_assigned_identity.aks.principal_id
}

resource "azurerm_role_assignment" "aks_network_contributor" {
  scope                = var.aks_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.aks.principal_id
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  count = var.shared_acr_id != null ? 1 : 0

  scope                = var.shared_acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.kubelet.principal_id
}

resource "azurerm_role_assignment" "agic_appgw" {
  scope                = azurerm_application_gateway.main.id
  role_definition_name = "Contributor"
  principal_id         = azurerm_kubernetes_cluster.this.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
}

resource "azurerm_role_assignment" "agic_subnet_network_contributor" {
  scope                = var.app_gateway_subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_kubernetes_cluster.this.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
}

resource "azurerm_role_assignment" "agic_rg_reader" {
  scope                = azurerm_resource_group.this.id
  role_definition_name = "Reader"
  principal_id         = azurerm_kubernetes_cluster.this.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
}

resource "azurerm_role_assignment" "agic_appgw_identity_mio" {
  scope                = azurerm_user_assigned_identity.app_gateway.id
  role_definition_name = "Managed Identity Operator"
  principal_id         = azurerm_kubernetes_cluster.this.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
}
