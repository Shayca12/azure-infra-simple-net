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