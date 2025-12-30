variable "Resource_Group" {
  type    = string
  default = "rg-shay"

}

variable "location" {
  type    = string
  default = "westeurope"

}


variable "vnet_cidr" {
  type    = string
  default = "10.0.0.0/16"
}


variable "public_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

variable "name_prefix" {
  type    = string
  default = "simplenet-dev-westeurope-001"

}