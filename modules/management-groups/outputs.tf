output "enterprise_root_id" {
  value = azurerm_management_group.enterprise_root.id
}

output "platform_group_ids" {
  value = { for k, v in azurerm_management_group.platform_children : k => v.id }
}

output "landing_zone_group_ids" {
  value = { for k, v in azurerm_management_group.lz_children : k => v.id }
}
