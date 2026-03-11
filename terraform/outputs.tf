# ============================================================
# Azure Firewall Premium - Outputs
# ============================================================

output "resource_group_name" {
  description = "Resource group name"
  value       = azurerm_resource_group.main.name
}

output "firewall_name" {
  description = "Azure Firewall name"
  value       = azurerm_firewall.main.name
}

output "firewall_private_ip" {
  description = "Azure Firewall private IP (for route tables)"
  value       = azurerm_firewall.main.ip_configuration[0].private_ip_address
}

output "firewall_public_ip" {
  description = "Azure Firewall public IP"
  value       = azurerm_public_ip.firewall.ip_address
}

output "firewall_mgmt_public_ip" {
  description = "Firewall management public IP"
  value       = azurerm_public_ip.firewall_mgmt.ip_address
}

output "firewall_policy_id" {
  description = "Firewall Policy ID"
  value       = azurerm_firewall_policy.main.id
}

output "hub_vnet_id" {
  description = "Hub VNet ID (for peering)"
  value       = azurerm_virtual_network.hub.id
}

output "hub_vnet_name" {
  description = "Hub VNet name"
  value       = azurerm_virtual_network.hub.name
}

output "workload_subnet_id" {
  description = "Workload subnet ID"
  value       = azurerm_subnet.workload.id
}

output "dmz_subnet_id" {
  description = "DMZ subnet ID"
  value       = azurerm_subnet.dmz.id
}

output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID"
  value       = azurerm_log_analytics_workspace.main.id
}

output "route_table_id" {
  description = "Route table ID (associate with spoke subnets)"
  value       = azurerm_route_table.workload.id
}

output "key_vault_id" {
  description = "Key Vault ID for TLS certificates"
  value       = var.enable_tls_inspection ? azurerm_key_vault.firewall[0].id : null
}

output "deployment_summary" {
  description = "Summary of deployed resources"
  value = {
    firewall_sku      = var.firewall_sku_tier
    idps_enabled      = var.enable_idps
    idps_mode         = var.idps_mode
    tls_inspection    = var.enable_tls_inspection
    threat_intel      = var.threat_intel_mode
    dns_proxy         = var.enable_dns_proxy
    availability_zones = ["1", "2", "3"]
    location          = var.location
  }
}
