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

    db_subnet_id = module.Network.private_subnet_id
    share_quota_gb = 100
  
}