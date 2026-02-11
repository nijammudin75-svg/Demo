#provider block

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.58.0"
    }
  }
}

provider "azurerm" {
  features {}

subscription_id = "83cb1443-566c-4a3f-a92f-0efdf6025cf9"

}

# main.tf

# Resource Group
resource "azurerm_resource_group" "Demo" {
  name     = "myResourceGroup"
  location = "eastus"
}

# Virtual Network
resource "azurerm_virtual_network" "Demo" {
  name                = "myVNet"
  address_space        = ["10.0.0.0/16"]
  location            = azurerm_resource_group.Demo.location
  resource_group_name = azurerm_resource_group.Demo.name
}
# Subnet
resource "azurerm_subnet" "Demo" {
  name                 = "mySubnet"
  resource_group_name  = azurerm_resource_group.Demo.name
  virtual_network_name = azurerm_virtual_network.Demo.name
  address_prefixes     = ["10.0.1.0/24"]
}

# Network Interface
resource "azurerm_network_interface" "Demo" {
  name                = "my"
  location            = azurerm_resource_group.Demo.location
  resource_group_name = azurerm_resource_group.Demo.name

  ip_configuration {
    name                          = "internal"
    subnet_id                    = azurerm_subnet.Demo.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.Demo.id
  }
}

# Public IP
resource "azurerm_public_ip" "Demo" {
  name                = "myPublicIP"
  location            = azurerm_resource_group.Demo.location
  resource_group_name = azurerm_resource_group.Demo.name
  allocation_method   = "Static"
}


resource "azurerm_windows_virtual_machine" "Demovm" {
  name                = "myWindowsVM"
  resource_group_name = azurerm_resource_group.Demo.name
  location            = azurerm_resource_group.Demo.location
  size                = "Standard_B1s"

  admin_username = "azureuser"
  admin_password = "P@ssword1234!"  # Must meet Azure complexity rules

  network_interface_ids = [
    azurerm_network_interface.Demo.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }
}
