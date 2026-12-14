variable "environment" {
  type = string
}

variable "location" {
  type = string
}

variable "unique_suffix" {
  type = string
}

variable "log_retention_days" {
  type    = number
  default = 90
}

variable "purge_protection_enabled" {
  type    = bool
  default = true
}

variable "private_endpoints_subnet_id" {
  type = string
}

variable "kv_private_dns_zone_id" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
