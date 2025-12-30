output "app_public_ip" {
  description = "The public IP address of the application server"
  value       = azurerm_public_ip.app_pip.ip_address
  
}

output "db_priavte_ip" {
    description = "The private IP address of the database server"
    value       = azurerm_network_interface.db_nic.private_ip_address
  
}