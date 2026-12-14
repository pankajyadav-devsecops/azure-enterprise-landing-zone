locals {
  environment = "prod"
  common_tags = {
    Environment = "prod"
    Owner       = "Platform-DevSecOps"
    ManagedBy   = "Terraform"
    CostCenter  = "CC-1000"
    Criticality = "Tier-1"
  }
}

module "management_groups" {
  source     = "../../modules/management-groups"
  org_prefix = var.org_prefix
}

module "hub" {
  source                = "../../modules/hub-network"
  environment           = local.environment
  location              = var.location
  hub_address_space     = "10.30.0.0/16"
  firewall_subnet_prefix = "10.30.1.0/26"
  bastion_subnet_prefix  = "10.30.2.0/26"
  gateway_subnet_prefix  = "10.30.3.0/27"
  firewall_sku_tier     = "Premium"
  enable_ddos_plan      = true
  tags                  = local.common_tags
}

module "spoke_core" {
  source                  = "../../modules/spoke-workload"
  environment             = local.environment
  location                = var.location
  workload_name           = "core"
  spoke_address_space     = "10.31.0.0/16"
  app_subnet_prefix       = "10.31.1.0/24"
  pe_subnet_prefix        = "10.31.2.0/24"
  hub_vnet_id             = module.hub.hub_vnet_id
  hub_vnet_name           = module.hub.hub_vnet_name
  hub_resource_group_name = module.hub.hub_resource_group_name
  firewall_private_ip     = module.hub.firewall_private_ip
  tags                    = local.common_tags
}

module "security" {
  source                      = "../../modules/security-baseline"
  environment                 = local.environment
  location                    = var.location
  unique_suffix               = var.unique_suffix
  log_retention_days          = 365
  purge_protection_enabled    = true
  private_endpoints_subnet_id = module.spoke_core.private_endpoints_subnet_id
  kv_private_dns_zone_id      = module.hub.private_dns_zone_ids["privatelink.vaultcore.azure.net"]
  tags                        = local.common_tags
}
