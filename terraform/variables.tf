# ============================================================
# Azure Firewall Premium - Variables
# Sentinel Agents - Enterprise Security Project
# ============================================================

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
  sensitive   = true
}

variable "tenant_id" {
  description = "Azure AD Tenant ID"
  type        = string
  sensitive   = true
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "sentinel-fw"
}

variable "environment" {
  description = "Environment (dev, staging, production)"
  type        = string
  default     = "production"
  validation {
    condition     = contains(["dev", "staging", "production"], var.environment)
    error_message = "Environment must be dev, staging, or production."
  }
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "brazilsouth"
}

variable "vnet_address_space" {
  description = "Address space for the Hub VNet"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "firewall_subnet_prefix" {
  description = "Address prefix for AzureFirewallSubnet (min /26)"
  type        = string
  default     = "10.0.1.0/26"
}

variable "firewall_mgmt_subnet_prefix" {
  description = "Address prefix for AzureFirewallManagementSubnet"
  type        = string
  default     = "10.0.2.0/26"
}

variable "workload_subnet_prefix" {
  description = "Address prefix for workload subnet"
  type        = string
  default     = "10.0.10.0/24"
}

variable "dmz_subnet_prefix" {
  description = "Address prefix for DMZ subnet"
  type        = string
  default     = "10.0.20.0/24"
}

variable "firewall_sku_tier" {
  description = "Firewall SKU tier"
  type        = string
  default     = "Premium"
  validation {
    condition     = contains(["Standard", "Premium"], var.firewall_sku_tier)
    error_message = "SKU must be Standard or Premium."
  }
}

variable "threat_intel_mode" {
  description = "Threat intelligence mode"
  type        = string
  default     = "Deny"
  validation {
    condition     = contains(["Alert", "Deny", "Off"], var.threat_intel_mode)
    error_message = "Must be Alert, Deny, or Off."
  }
}

variable "enable_idps" {
  description = "Enable Intrusion Detection and Prevention System"
  type        = bool
  default     = true
}

variable "idps_mode" {
  description = "IDPS mode (Alert or Deny)"
  type        = string
  default     = "Deny"
}

variable "enable_tls_inspection" {
  description = "Enable TLS inspection for encrypted traffic"
  type        = bool
  default     = true
}

variable "dns_servers" {
  description = "Custom DNS servers"
  type        = list(string)
  default     = ["168.63.129.16"]
}

variable "enable_dns_proxy" {
  description = "Enable DNS proxy on the firewall"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Log retention in days"
  type        = number
  default     = 90
}

variable "allowed_fqdns" {
  description = "List of allowed FQDNs for application rules"
  type        = list(string)
  default = [
    "*.microsoft.com",
    "*.azure.com",
    "*.windows.net",
    "*.ubuntu.com",
    "*.docker.io",
    "*.docker.com",
    "*.githubusercontent.com",
    "*.github.com"
  ]
}

variable "blocked_fqdns" {
  description = "List of blocked FQDNs"
  type        = list(string)
  default = [
    "*.torproject.org",
    "*.onion",
    "*.darknet.*"
  ]
}

variable "nat_rules" {
  description = "DNAT rules for inbound traffic"
  type = list(object({
    name                = string
    protocols           = list(string)
    destination_ports   = list(string)
    translated_address  = string
    translated_port     = string
    source_addresses    = list(string)
  }))
  default = [
    {
      name               = "allow-ssh-bastion"
      protocols          = ["TCP"]
      destination_ports  = ["2222"]
      translated_address = "10.0.10.10"
      translated_port    = "22"
      source_addresses   = ["*"]
    },
    {
      name               = "allow-https-web"
      protocols          = ["TCP"]
      destination_ports  = ["443"]
      translated_address = "10.0.20.10"
      translated_port    = "443"
      source_addresses   = ["*"]
    }
  ]
}

variable "tags" {
  description = "Tags for all resources"
  type        = map(string)
  default = {
    Project     = "Azure Firewall Premium"
    ManagedBy   = "Terraform"
    Team        = "Sentinel Agents"
    Environment = "production"
    CostCenter  = "SEC-001"
  }
}
