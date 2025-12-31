resource "azurerm_virtual_network" "vnet_SimpleNet" {
  name                = local.vnet_name
  address_space       = [var.vnet_cidr]
  location            = var.location
  resource_group_name = var.Resource_Group

}

resource "azurerm_subnet" "public_subnet" {
  name                 = local.public_subnet_name
  resource_group_name  = var.Resource_Group
  virtual_network_name = azurerm_virtual_network.vnet_SimpleNet.name
  address_prefixes     = [var.public_subnet_cidr]
  service_endpoints    = ["Microsoft.Storage"]

}

resource "azurerm_subnet" "private_subnet" {
  name                 = local.private_subnet_name
  resource_group_name  = var.Resource_Group
  virtual_network_name = azurerm_virtual_network.vnet_SimpleNet.name
  address_prefixes     = [var.private_subnet_cidr]

  service_endpoints = ["Microsoft.Storage"]

}