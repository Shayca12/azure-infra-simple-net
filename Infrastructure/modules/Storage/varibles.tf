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
  default = "simplenet-dev-westeurope"

}

variable "vnet_id" {
  type    = string
  default = ""
}

variable "db_subnet_id" {
  type    = string
  default = ""

}

variable "share_quota_gb" {
  type    = number
  default = 100

}

variable "storage_account_name" {
  type = string


}

variable "my_public_ip" {
  type        = string
  description = "Temporary public IP for Terraform to create the file share (x.x.x.x)"

}
