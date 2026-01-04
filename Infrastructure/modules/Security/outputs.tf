output "public_subnet_nsg" {
  description = "The NSG associated with the Public Subnet"
  value       = azurerm_network_security_group.public_subnet.id

}

output "private_subnet_nsg" {
  description = "The NSG associated with the Private Subnet"
  value       = azurerm_network_security_group.private_subnet.id

}