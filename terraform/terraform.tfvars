# ============================================================
# Azure Firewall Premium - Production Values
# WARNING: Update subscription_id and tenant_id before applying
# ============================================================

subscription_id = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
tenant_id       = "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"

project_name = "sentinel-fw"
environment  = "production"
location     = "brazilsouth"

# Network
vnet_address_space          = ["10.0.0.0/16"]
firewall_subnet_prefix      = "10.0.1.0/26"
firewall_mgmt_subnet_prefix = "10.0.2.0/26"
workload_subnet_prefix      = "10.0.10.0/24"
dmz_subnet_prefix           = "10.0.20.0/24"

# Firewall
firewall_sku_tier      = "Premium"
threat_intel_mode      = "Deny"
enable_idps            = true
idps_mode              = "Deny"
enable_tls_inspection  = true
enable_dns_proxy       = true

# DNS
dns_servers = ["168.63.129.16"]

# Logging
log_retention_days = 90

# Allowed FQDNs
allowed_fqdns = [
  "*.microsoft.com",
  "*.azure.com",
  "*.windows.net",
  "*.ubuntu.com",
  "*.docker.io",
  "*.docker.com",
  "*.githubusercontent.com",
  "*.github.com",
  "*.npmjs.org",
  "*.pypi.org"
]

# NAT Rules
nat_rules = [
  {
    name               = "allow-ssh-bastion"
    protocols          = ["TCP"]
    destination_ports  = ["2222"]
    translated_address = "10.0.10.10"
    translated_port    = "22"
    source_addresses   = ["0.0.0.0/0"]
  },
  {
    name               = "allow-https-web"
    protocols          = ["TCP"]
    destination_ports  = ["443"]
    translated_address = "10.0.20.10"
    translated_port    = "443"
    source_addresses   = ["0.0.0.0/0"]
  },
  {
    name               = "allow-https-api"
    protocols          = ["TCP"]
    destination_ports  = ["8443"]
    translated_address = "10.0.20.20"
    translated_port    = "443"
    source_addresses   = ["0.0.0.0/0"]
  }
]

# Tags
tags = {
  Project     = "Azure Firewall Premium"
  ManagedBy   = "Terraform"
  Team        = "Sentinel Agents"
  Environment = "production"
  CostCenter  = "SEC-001"
  Client      = "Enterprise"
}
