resource "azurerm_resource_group" "main" {
  name     = var.main_resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "main" {
  name                = "vnet-devops-lab"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = var.vnet_addresses_space #Assign VNET scope
}

resource "azurerm_subnet" "management" {

  name                 = "management-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.management_subnet
}

resource "azurerm_subnet" "kubernetes" {

  name                 = "kubernetes-subnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = var.kubernetes_subnet
}

module "security" {
  source = "./modules/security"

  admin_ip                     = var.admin_ip
  root_resource_group_location = azurerm_resource_group.main.location
  root_resource_group_name     = azurerm_resource_group.main.name
}

resource "azurerm_subnet_network_security_group_association" "kubernetes" {
  subnet_id = azurerm_subnet.kubernetes.id

  network_security_group_id = (
    module.security.nsg_id
  )
}


module "control_plane" {
  source = "./modules/virtual-machine"

  vm_name             = "k8s-cp-01"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = azurerm_subnet.kubernetes.id

  admin_ssh_public_key = var.admin_ssh_public_key
  create_public_ip     = true
}

module "worker_01" {
  source = "./modules/virtual-machine"

  vm_name             = "k8s-worker-01"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = azurerm_subnet.kubernetes.id

  admin_ssh_public_key = var.admin_ssh_public_key
}

module "worker_02" {
  source = "./modules/virtual-machine"

  vm_name             = "k8s-worker-02"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = azurerm_subnet.kubernetes.id

  admin_ssh_public_key = var.admin_ssh_public_key
}