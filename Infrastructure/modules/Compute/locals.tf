locals {
  db_cloud_init = templatefile("${path.module}/cloudinit_db.yaml.tftpl", {
    db_name        = var.db_name
    db_user        = var.db_user
    db_password    = var.db_password
    app_subnet_cidr= var.app_subnet_cidr
    mount_path     = var.mount_path
  })

  app_cloud_init = templatefile("${path.module}/cloudinit_app.yaml.tftpl", {
    db_private_ip = azurerm_network_interface.db_nic.ip_configuration[0].private_ip_address
    db_name       = var.db_name
    db_user       = var.db_user
    db_password   = var.db_password
    app_port      = var.app_port
  })
}
