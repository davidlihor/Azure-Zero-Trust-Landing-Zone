resource "azurerm_cdn_frontdoor_profile" "main" {
  name                = module.naming.cdn_frontdoor_profile.name
  resource_group_name = azurerm_resource_group.connectivity.name
  sku_name            = "Premium_AzureFrontDoor"
  tags                = local.common_tags
}

resource "azurerm_cdn_frontdoor_endpoint" "main" {
  name                     = module.naming.cdn_frontdoor_endpoint.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  tags                     = local.common_tags
}

resource "azurerm_cdn_frontdoor_firewall_policy" "waf" {
  name                              = replace("wafafd${module.naming.cdn_profile.name}", "-", "")
  resource_group_name               = azurerm_resource_group.connectivity.name
  sku_name                          = azurerm_cdn_frontdoor_profile.main.sku_name
  enabled                           = true
  mode                              = "Prevention"
  custom_block_response_status_code = 403
  tags                              = local.common_tags

  managed_rule {
    type    = "Microsoft_DefaultRuleSet"
    version = "2.1"
    action  = "Block"
  }

  managed_rule {
    type    = "Microsoft_BotManagerRuleSet"
    version = "1.0"
    action  = "Block"
  }
}

resource "azurerm_cdn_frontdoor_security_policy" "main" {
  name                     = "secpol-afd-${module.naming.cdn_profile.name}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = azurerm_cdn_frontdoor_firewall_policy.waf.id

      association {
        domain {
          cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_endpoint.main.id
        }
        patterns_to_match = ["/*"]
      }
    }
  }
}

resource "azurerm_cdn_frontdoor_origin_group" "main" {
  name                     = "og-${var.workload}-${var.environment}"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id

  load_balancing {
    sample_size                 = 4
    successful_samples_required = 3
  }

  health_probe {
    path                = "/"
    request_type        = "HEAD"
    protocol            = "Http"
    interval_in_seconds = 30
  }
}

resource "azapi_resource" "frontdoor_origin_agw" {
  count     = var.app_gateway_id != null ? 1 : 0
  type      = "Microsoft.Cdn/profiles/originGroups/origins@2024-02-01"
  name      = "origin-agw-${var.workload}-${var.environment}"
  parent_id = azurerm_cdn_frontdoor_origin_group.main.id

  body = {
    properties = {
      hostName                    = var.app_gateway_private_ip
      httpPort                    = 80
      httpsPort                   = 443
      originHostHeader            = var.app_gateway_private_ip
      priority                    = 1
      weight                      = 1000
      enabledState                = "Enabled"
      enforceCertificateNameCheck = true

      sharedPrivateLinkResource = {
        privateLink = {
          id = var.app_gateway_id
        }
        groupId             = "frontend-private"
        privateLinkLocation = var.app_gateway_location
        requestMessage      = "Allow Front Door -> App Gateway connection"
      }
    }
  }
}

resource "azurerm_cdn_frontdoor_route" "main" {
  count                         = var.app_gateway_id != null ? 1 : 0
  name                          = "route-default"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.main.id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.main.id
  cdn_frontdoor_origin_ids      = [azapi_resource.frontdoor_origin_agw[0].id]

  supported_protocols    = ["Http", "Https"]
  patterns_to_match      = ["/*"]
  forwarding_protocol    = "HttpOnly"
  link_to_default_domain = true
  https_redirect_enabled = true
}
