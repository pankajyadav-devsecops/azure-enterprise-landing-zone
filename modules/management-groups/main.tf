resource "azurerm_management_group" "enterprise_root" {
  display_name = "${var.org_prefix}-Enterprise-Root"
  name         = "${lower(var.org_prefix)}-root"
}

resource "azurerm_management_group" "platform" {
  display_name               = "Platform"
  name                       = "${lower(var.org_prefix)}-platform"
  parent_management_group_id = azurerm_management_group.enterprise_root.id
}

resource "azurerm_management_group" "landing_zones" {
  display_name               = "Landing Zones"
  name                       = "${lower(var.org_prefix)}-landing-zones"
  parent_management_group_id = azurerm_management_group.enterprise_root.id
}

resource "azurerm_management_group" "sandbox" {
  display_name               = "Sandbox"
  name                       = "${lower(var.org_prefix)}-sandbox"
  parent_management_group_id = azurerm_management_group.enterprise_root.id
}

resource "azurerm_management_group" "platform_children" {
  for_each                   = toset(["identity", "management", "connectivity"])
  display_name               = title(each.value)
  name                       = "${lower(var.org_prefix)}-platform-${each.value}"
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group" "lz_children" {
  for_each                   = toset(["corp", "online"])
  display_name               = title(each.value)
  name                       = "${lower(var.org_prefix)}-lz-${each.value}"
  parent_management_group_id = azurerm_management_group.landing_zones.id
}
