locals {
  common_tags = {
    Project     = "Project2"
    Environment = "production"
    StudentName = "Muad Aladl"
  }
}

# The folder that holds everything in this project
resource "azurerm_resource_group" "rg" {
  name     = "${var.student_name}-proj2-aci-rg"
  location = var.location
  tags     = local.common_tags
}

# Runs the Docker Hub image without any virtual machine to manage
resource "azurerm_container_group" "app" {
  name                = "${var.student_name}-aci"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  os_type             = "Linux"
  restart_policy      = "Always"

  # Public address: http://<dns label>.<region>.azurecontainer.io
  ip_address_type = "Public"
  dns_name_label  = "${var.student_name}-proj2"

  container {
    name   = "web"
    image  = "${var.docker_image}:${var.image_tag}"
    cpu    = 0.5
    memory = 0.5

    ports {
      port     = var.container_port
      protocol = "TCP"
    }
  }

  tags = local.common_tags
}
