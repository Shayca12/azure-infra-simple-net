data "azurerm_resource_group" "existing" {
  name = var.Resource_Group
}

module "Network" {
  source         = "./modules/Network"
  Resource_Group = var.Resource_Group
  location       = var.location
  name_prefix    = local.name_prefix

  vnet_cidr           = "10.0.0.0/16"
  public_subnet_cidr  = "10.0.1.0/24"
  private_subnet_cidr = "10.0.2.0/24"
}


module "Security" {
  source              = "./modules/Security"
  resource_group_name = var.Resource_Group
  location            = var.location
  name_prefix         = local.name_prefix
  app_port            = 5000

  app_subnet_cidr = "10.0.1.0/24"

}

module "Storage" {
  source              = "./modules/Storage"
  resource_group_name = var.Resource_Group
  location            = var.location
  name_prefix         = local.name_prefix

  db_subnet_id         = module.Network.private_subnet_id
  share_quota_gb       = 100
  my_public_ip         = var.my_public_ip
  storage_account_name = local.storage_account_name


}

module "Compute" {
  source              = "./modules/Compute"
  resource_group_name = var.Resource_Group
  location            = var.location
  name_prefix         = local.name_prefix

  public_subnet_id  = module.Network.public_subnet_id
  private_subnet_id = module.Network.private_subnet_id

  app_nsg_id = module.Security.public_subnet_nsg
  db_nsg_id  = module.Security.private_subnet_nsg

  storage_account_name = module.Storage.storage_account_name
  storage_share_name   = module.Storage.storage_share_name
  mount_path           = "/mnt/storage"

  # ✅ DB secrets/config passed to DB cloud-init
  db_name     = var.db_name
  db_user     = var.db_user
  db_password = var.db_password

  # (וגם אל תשכח שיש לך admin_username ו ssh_public_key אם Compute דורש)
  admin_username = var.admin_username
  ssh_public_key = var.ssh_public_key
}
