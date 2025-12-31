resource "azurerm_storage_account" "st_account" {
  name                       = var.storage_account_name
  resource_group_name        = var.resource_group_name
  location                   = var.location
  account_tier               = "Premium"
  account_replication_type   = "LRS"
  account_kind               = "FileStorage"
  https_traffic_only_enabled = false




  tags = {
    environment = "dev"

  }

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = [var.db_subnet_id]

    ip_rules = ["${var.my_public_ip}/30"]

  }




}

resource "azurerm_storage_share" "file_share" {
  name                 = "dbdata"
  storage_account_name = azurerm_storage_account.st_account.name
  quota                = var.share_quota_gb
  enabled_protocol     = "NFS"


}

