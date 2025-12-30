variable "resource_group_name" {
    type = string
    default = "rg-shay"
}

variable "location" {
    type = string
    default = "westeurope"
}

variable "name_prefix" {
    type = string
    default = "simplenet-dev-westeurope-001"
  
}

variable "private_subnet_id" {
    type = string
    default = azurerm_subnet.Network.subnet.private_subnet.id
  }

variable "db_nsg_id" {
    type = string
    default = azurerm_network_security_group.private_subnet.id
  
}

variable "storage_account_name" {
    type = string
    default = "simplenetworksa"
  
}

variable "file_share_name" {
    type = string
    default = "dbdata"

}

variable "mount_path" {
    type = string
    default = "/mnt/dbdata"
  
}

variable "public_subnet_id" {
    type = string
    default = azurerm_subnet.Network.subnet.public_subnet.id
  
}

variable "app_nsg_id" {
    type = string
    default = azurerm_network_security_group.public_subnet.id
  
}

variable "storage_share_name" {
    type = string
    default = "dbdata"
  
}

variable "app_subnet_cidr" {
    type = string
    default = "10.0.1.0/24"
  
}