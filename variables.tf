variable "student_name" {
  description = "Student name, used in resource names"
  type        = string
  default     = "muad-aladl"
}

variable "location" {
  description = "Azure region (must be allowed by the Azure for Students policy)"
  type        = string
  default     = "denmarkeast"
}

variable "docker_image" {
  description = "Public Docker Hub image, without the tag"
  type        = string
  default     = "muad03/cloudscale-aci"
}

variable "image_tag" {
  description = "Version of the image to run"
  type        = string
  default     = "v2"
}

variable "container_port" {
  description = "Port the web server listens on"
  type        = number
  default     = 80
}
