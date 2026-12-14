variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "workload_name" {
  type = string
}

variable "spoke_address_space" {
  type = string
}

variable "app_subnet_prefix" {
  type = string
}

variable "pe_subnet_prefix" {
  type = string
}

variable "hub_vnet_id" {
  type = string
}

variable "hub_vnet_name" {
  type = string
}

variable "hub_resource_group_name" {
  type = string
}

variable "firewall_private_ip" {
  type = string
}

variable "use_remote_gateways" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
