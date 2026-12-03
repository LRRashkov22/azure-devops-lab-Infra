resource "azurerm_resource_group" "main" {
  name     = var.main_resource_group_name
  location = var.location
}

module "network" {
  source = "./modules/network"

  root_resource_group_location = azurerm_resource_group.main.location
  root_resource_group_name     = azurerm_resource_group.main.name
  vnet_address_space           = var.vnet_addresses_space #Assign VNET scope
  k8s_subnet_prefix            = var.kubernetes_subnet
  gateway_subnet_prefix        = var.gateway_subnet
}

module "security" {
  source = "./modules/security"

  admin_ip                     = var.admin_ip
  root_resource_group_location = azurerm_resource_group.main.location
  root_resource_group_name     = azurerm_resource_group.main.name
}

resource "azurerm_subnet_network_security_group_association" "kubernetes" {
  subnet_id = module.network.kubernetes_subnet_id

  network_security_group_id = (
    module.security.nsg_id
  )
}


module "control_plane" {
  source = "./modules/virtual-machine"

  vm_name             = "k8s-cp-01"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = module.network.kubernetes_subnet_id

  private_ip_address   = "10.10.10.5"
  admin_ssh_public_key = var.admin_ssh_public_key
  create_public_ip     = true
}

module "worker_01" {
  source = "./modules/virtual-machine"

  vm_name             = "k8s-worker-01"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = module.network.kubernetes_subnet_id

  private_ip_address   = "10.10.10.4"
  admin_ssh_public_key = var.admin_ssh_public_key
}

module "worker_02" {
  source = "./modules/virtual-machine"

  vm_name             = "k8s-worker-02"
  location            = var.location
  resource_group_name = azurerm_resource_group.main.name
  subnet_id           = module.network.kubernetes_subnet_id

  private_ip_address   = "10.10.10.6"
  admin_ssh_public_key = var.admin_ssh_public_key
}

moved {
  from = azurerm_virtual_network.main
  to   = module.network.azurerm_virtual_network.main
}

moved {
  from = azurerm_subnet.management
  to   = module.network.azurerm_subnet.management
}

moved {
  from = azurerm_subnet.kubernetes
  to   = module.network.azurerm_subnet.kubernetes
}

module "ingress_load_balancer" {
  source = "./modules/load-balancer"

  location            = var.location
  resource_group_name = var.main_resource_group_name
  subnet_id           = module.network.kubernetes_subnet_id

  worker_nic_ids = {
    worker-01 = module.worker_01.network-nic-id
    worker-02 = module.worker_02.network-nic-id
  }
}
