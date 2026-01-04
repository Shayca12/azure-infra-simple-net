variable "resource_group_name" {
  type    = string
  default = "rg-shay"
}

variable "location" {
  type    = string
  default = "westeurope"

}

variable "name_prefix" {
  type    = string
  default = "simplenet-dev-westeurope-001"

}

variable "app_port" {
  type    = number
  default = 5000

}

variable "app_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"

}

variable "my_public_ip" {
  type        = string
  description = "Your public IP (x.x.x.x) for SSH access"
  default     = "212.199.39.28"
}
