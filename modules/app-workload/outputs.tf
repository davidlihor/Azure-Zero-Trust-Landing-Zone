output "app_gateway_id" {
  value = azurerm_application_gateway.main.id
}

output "app_gateway_private_ip" {
  value = var.app_gateway_private_ip
}

output "app_gateway_location" {
  value = azurerm_resource_group.this.location
}
