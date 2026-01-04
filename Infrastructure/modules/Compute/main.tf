resource "azurerm_public_ip" "app_pip" {
  name                = "pip-${var.name_prefix}-app"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    environment = "dev"

  }
}

resource "azurerm_network_interface" "app_nic" {
  name                = "nic-${var.name_prefix}-app"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.public_subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.app_pip.id
  }

  tags = {
    environment = "dev"

  }
}

resource "azurerm_network_interface_security_group_association" "app_nic_nsg_assoc" {
  network_interface_id      = azurerm_network_interface.app_nic.id
  network_security_group_id = var.app_nsg_id

}


resource "azurerm_linux_virtual_machine" "app_vm" {
  name                = "vm-${var.name_prefix}-app"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.app_vm_size

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.app_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    name                 = "osdisk-${var.name_prefix}-app"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  tags = {
    environment = "dev"
  }

  custom_data = base64encode(local.app_cloud_init)


}

resource "azurerm_network_interface" "db_nic" {
  name                = "nic-${var.name_prefix}-db"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = var.private_subnet_id
    private_ip_address_allocation = "Dynamic"
  }

  tags = {
    environment = "dev"

  }
}

resource "azurerm_network_interface_security_group_association" "db_nic_nsg_assoc" {
  network_interface_id      = azurerm_network_interface.db_nic.id
  network_security_group_id = var.db_nsg_id

}

resource "azurerm_managed_disk" "db_data" {
  name                 = "datadisk-${var.name_prefix}-db"
  location             = var.location
  resource_group_name  = var.resource_group_name
  storage_account_type = "StandardSSD_LRS"
  create_option        = "Empty"
  disk_size_gb         = 32
}

resource "azurerm_virtual_machine_data_disk_attachment" "db_data_attach" {
  managed_disk_id    = azurerm_managed_disk.db_data.id
  virtual_machine_id = azurerm_linux_virtual_machine.db_vm.id
  lun                = 0
  caching            = "ReadWrite"
}




resource "azurerm_linux_virtual_machine" "db_vm" {
  name                = "vm-${var.name_prefix}-db"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.db_vm_size

  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.db_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    name                 = "osdisk-${var.name_prefix}-db"
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(local.db_cloud_init)

  

  tags = {
    environment = "dev"


  }

}