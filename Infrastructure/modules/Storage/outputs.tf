output "storage_account_name" {
  description = "Storage account name"
  value       = azurerm_storage_account.st_account.name
}

output "storage_share_name" {
  description = "Storage share name"
  value       = azurerm_storage_share.file_share.name
}
