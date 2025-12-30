locals {
  vnet_name           = "vnet-${var.name_prefix}"
  public_subnet_name  = "subnet-${var.name_prefix}-public"
  private_subnet_name = "subnet-${var.name_prefix}-private"
}