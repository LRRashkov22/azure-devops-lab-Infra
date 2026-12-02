variable "root_resource_group_location" {
  type = string
}

variable "root_resource_group_name" {
  type = string
}

variable "vnet_address_space" {
  type = list(string)
}

variable "k8s_subnet_prefix" {
  type = list(string)
}

variable "gateway_subnet_prefix" {
  type = list(string)
}
