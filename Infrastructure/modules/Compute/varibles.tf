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

variable "private_subnet_id" {
  type = string

}

variable "db_nsg_id" {
  type = string


}

variable "storage_account_name" {
  type    = string
  default = "simplenetworksa"

}

variable "mount_path" {
  type    = string
  default = "/mnt/dbdata"

}

variable "public_subnet_id" {
  type = string


}

variable "app_nsg_id" {
  type = string


}

variable "storage_share_name" {
  type    = string
  default = "dbdata"

}

variable "app_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"

}

variable "admin_username" {
  type = string


}

variable "ssh_public_key" {
  type = string


}

variable "app_vm_size" {
  type    = string
  default = "Standard_B1s"

}

variable "db_vm_size" {
  type    = string
  default = "Standard_B2s"

}

variable "db_name" {
  type = string
}

variable "db_user" {
  type = string
}

variable "db_password" {
  type      = string
  sensitive = true
}
