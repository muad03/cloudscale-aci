output "resource_group_name" {
  description = "Resource group that holds the project"
  value       = azurerm_resource_group.rg.name
}

output "public_ip" {
  description = "Public IP address of the container"
  value       = azurerm_container_group.app.ip_address
}

output "website_url" {
  description = "Open this in the browser"
  value       = "http://${azurerm_container_group.app.fqdn}"
}

output "running_image" {
  description = "Image and version that is deployed"
  value       = "${var.docker_image}:${var.image_tag}"
}
