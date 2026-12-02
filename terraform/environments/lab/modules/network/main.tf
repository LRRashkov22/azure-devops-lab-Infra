resource "azurerm_virtual_network" "main" {
  name                = "vnet-devops-lab"
  location            = var.root_resource_group_location
  resource_group_name = var.root_resource_group_name
  address_space       = var.vnet_address_space #Assign VNET scope
}

resource "azurerm_subnet" "gateway" {

  name                 = "GatewaySubnet"
  resource_group_name  = var.root_resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.gateway_subnet_prefix
}

resource "azurerm_subnet" "kubernetes" {

  name                 = "kubernetes-subnet"
  resource_group_name  = var.root_resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.k8s_subnet_prefix
}

moved {
  from = azurerm_subnet.management
  to   = azurerm_subnet.gateway
}
