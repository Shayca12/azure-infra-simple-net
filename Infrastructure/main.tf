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

  app_port        = 5000
  app_subnet_cidr = "10.0.1.0/24"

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

  admin_username = var.admin_username
  ssh_public_key = file(var.ssh_public_key_path)


  db_name     = var.db_name
  db_user     = var.db_user
  db_password = var.db_password

  app_subnet_cidr = "10.0.1.0/24"
  mount_path      = "/mnt/dbdata"
  app_port        = 5000
}

output "app_public_ip" {
  value = module.Compute.app_public_ip
}

output "db_private_ip" {
  value = module.Compute.db_private_ip
}
