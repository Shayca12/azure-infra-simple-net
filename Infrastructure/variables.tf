
variable "workload" {
  type    = string
  default = "SimpleNet"
}
variable "env" {
  type    = string
  default = "dev"
}
variable "location" {
  type    = string
  default = "westeurope"
}
variable "region" {
  type    = string
  default = "weu"
}
variable "instance" {
  type    = string
  default = "001"
}
variable "Resource_Group" {
  type    = string
  default = "rg-shay"
}
variable "module_network_source" {
  type    = string
  default = "/modules/Network"
}

variable "admin_username" {
  type = string
}

variable "ssh_public_key" {
  type = string
}

variable "my_public_ip" {
  type = string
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
