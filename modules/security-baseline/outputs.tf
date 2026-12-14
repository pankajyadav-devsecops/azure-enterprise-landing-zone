output "log_analytics_workspace_id" {
  value = azurerm_log_analytics_workspace.core.id
}

output "key_vault_id" {
  value = azurerm_key_vault.core.id
}
