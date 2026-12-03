resource "azurerm_public_ip" "ingress-IP" {
  name                = "LB-public-Ip"
  location            = var.location
  resource_group_name = var.resource_group_name

  allocation_method = "Static"
  sku               = "Standard"
}

resource "azurerm_lb" "ingress-LB" {
  name                = "LB"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                 = "public-frontend-LB"
    public_ip_address_id = azurerm_public_ip.ingress-IP.id
  }
}

resource "azurerm_lb_backend_address_pool" "workers" {
  name            = "workers-pool"
  loadbalancer_id = azurerm_lb.ingress-LB.id
}

resource "azurerm_network_interface_backend_address_pool_association" "workers" {
  for_each = var.worker_nic_ids

  network_interface_id    = each.value
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.workers.id
}

resource "azurerm_lb_probe" "http" {
  name            = "haproxy-http-probe"
  loadbalancer_id = azurerm_lb.ingress-LB.id
  protocol        = "Tcp"
  port            = 31080
}

resource "azurerm_lb_probe" "https" {
  name            = "haproxy-https-probe"
  loadbalancer_id = azurerm_lb.ingress-LB.id
  protocol        = "Tcp"
  port            = 31443
}

resource "azurerm_lb_rule" "http" {
  name                           = "http-rule"
  loadbalancer_id                = azurerm_lb.ingress-LB.id
  frontend_ip_configuration_name = "public-frontend-LB"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.workers.id]
  probe_id                       = azurerm_lb_probe.http.id

  protocol      = "Tcp"
  frontend_port = 80
  backend_port  = 31080

  disable_outbound_snat = true
}

resource "azurerm_lb_rule" "https" {
  name                           = "https-rule"
  loadbalancer_id                = azurerm_lb.ingress-LB.id
  frontend_ip_configuration_name = "public-frontend-LB"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.workers.id]
  probe_id                       = azurerm_lb_probe.https.id

  protocol      = "Tcp"
  frontend_port = 443
  backend_port  = 31443

  disable_outbound_snat = true
}

resource "azurerm_lb_outbound_rule" "workers" {
  name            = "workers-outbound"
  loadbalancer_id = azurerm_lb.ingress-LB.id

  protocol                 = "All"
  backend_address_pool_id  = azurerm_lb_backend_address_pool.workers.id
  allocated_outbound_ports = 1024

  frontend_ip_configuration {
    name = "public-frontend-LB"
  }
}
