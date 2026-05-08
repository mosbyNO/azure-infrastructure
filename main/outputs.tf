output "resource_group_name" {
  description = "Name of the main resource group"
  value       = azurerm_resource_group.main.name
}

output "resource_group_id" {
  description = "ID of the main resource group"
  value       = azurerm_resource_group.main.id
}

output "vnet_id" {
  description = "ID of the virtual network"
  value       = azurerm_virtual_network.main.id
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet — used by the aks/ module"
  value       = azurerm_subnet.aks.id
}

output "acr_id" {
  description = "ID of the container registry"
  value       = azurerm_container_registry.main.id
}

output "acr_login_server" {
  description = "Login server URL for the container registry"
  value       = azurerm_container_registry.main.login_server
}

output "swa_default_hostname" {
  description = "Default hostname of the Static Web App"
  value       = azurerm_static_web_app.web.default_host_name
}

output "swa_api_key" {
  description = "Deployment token for the Static Web App — used in GitHub Actions"
  value       = azurerm_static_web_app.web.api_key
  sensitive   = true
}
