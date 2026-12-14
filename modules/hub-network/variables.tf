variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "hub_address_space" {
  type = string
}

variable "firewall_subnet_prefix" {
  type = string
}

variable "bastion_subnet_prefix" {
  type = string
}

variable "gateway_subnet_prefix" {
  type = string
}

variable "firewall_sku_tier" {
  type    = string
  default = "Standard"
}

variable "enable_ddos_plan" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}
