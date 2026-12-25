resource "azurerm_web_application_firewall_policy" "waf" {
  name                = "wafpol-${var.workload}-${var.environment}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = local.common_tags

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }

    managed_rule_set {
      type    = "Microsoft_BotManagerRuleSet"
      version = "1.0"
    }
  }
}

resource "azurerm_public_ip" "app_gateway" {
  name                = "pip-agw-${var.workload}-${var.environment}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = local.common_tags
}

resource "azurerm_user_assigned_identity" "app_gateway" {
  name                = "id-agw-${var.workload}-${var.environment}"
  resource_group_name = azurerm_resource_group.this.name
  location            = var.location
  tags                = local.common_tags
}

resource "azurerm_application_gateway" "main" {
  name                              = "agw-${var.workload}-${var.environment}"
  resource_group_name               = azurerm_resource_group.this.name
  location                          = var.location
  zones                             = ["1", "2", "3"]
  firewall_policy_id                = azurerm_web_application_firewall_policy.waf.id
  force_firewall_policy_association = true
  tags                              = local.common_tags

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = 1
    max_capacity = 5
  }

  ssl_policy {
    policy_type = "Predefined"
    policy_name = "AppGwSslPolicy20220101"
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.app_gateway.id]
  }

  gateway_ip_configuration {
    name      = "gateway-ip-config"
    subnet_id = var.app_gateway_subnet_id
  }

  frontend_ip_configuration {
    name                 = "frontend-public"
    public_ip_address_id = azurerm_public_ip.app_gateway.id
  }

  private_link_configuration {
    name = "agw-privatelink-config"

    ip_configuration {
      name                          = "pl-ip-config"
      subnet_id                     = var.app_gateway_privatelink_subnet_id
      private_ip_address_allocation = "Dynamic"
      primary                       = true
    }
  }

  frontend_ip_configuration {
    name                            = "frontend-private"
    subnet_id                       = var.app_gateway_subnet_id
    private_ip_address_allocation   = "Static"
    private_ip_address              = var.app_gateway_private_ip
    private_link_configuration_name = "agw-privatelink-config"
  }

  frontend_port {
    name = "port-80"
    port = 80
  }

  frontend_port {
    name = "port-443"
    port = 443
  }

  backend_address_pool {
    name = "default-backend-pool"
  }

  backend_http_settings {
    name                  = "default-http-settings"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = "default-listener"
    frontend_ip_configuration_name = "frontend-private"
    frontend_port_name             = "port-80"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "default-routing-rule"
    rule_type                  = "Basic"
    priority                   = 100
    http_listener_name         = "default-listener"
    backend_address_pool_name  = "default-backend-pool"
    backend_http_settings_name = "default-http-settings"
  }

  lifecycle {
    ignore_changes = [
      backend_address_pool,
      backend_http_settings,
      http_listener,
      probe,
      request_routing_rule,
      redirect_configuration,
      ssl_certificate,
      url_path_map,
      tags
    ]
  }
}
