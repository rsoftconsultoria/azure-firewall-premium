# ============================================================
# Azure Firewall Premium - Main Configuration
# Sentinel Agents - Enterprise Security Infrastructure
# ============================================================
# Architecture:
#   Hub VNet -> Azure Firewall Premium -> Spoke VNets
#   Features: IDPS, TLS Inspection, Threat Intel, URL Filtering
# ============================================================

locals {
  resource_prefix = "${var.project_name}-${var.environment}"
  fw_name         = "${local.resource_prefix}-fw"
  pip_name        = "${local.resource_prefix}-pip"
  vnet_name       = "${local.resource_prefix}-hub-vnet"
  policy_name     = "${local.resource_prefix}-policy"
  law_name        = "${local.resource_prefix}-law"
}

# ============================================================
# Resource Group
# ============================================================
resource "azurerm_resource_group" "main" {
  name     = "rg-${local.resource_prefix}"
  location = var.location
  tags     = var.tags
}

# ============================================================
# Log Analytics Workspace (for diagnostics)
# ============================================================
resource "azurerm_log_analytics_workspace" "main" {
  name                = local.law_name
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = var.tags
}

# ============================================================
# Hub Virtual Network
# ============================================================
resource "azurerm_virtual_network" "hub" {
  name                = local.vnet_name
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  address_space       = var.vnet_address_space
  dns_servers         = var.dns_servers
  tags                = var.tags
}

# AzureFirewallSubnet (required name, min /26)
resource "azurerm_subnet" "firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.firewall_subnet_prefix]
}

# AzureFirewallManagementSubnet (for forced tunneling)
resource "azurerm_subnet" "firewall_mgmt" {
  name                 = "AzureFirewallManagementSubnet"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.firewall_mgmt_subnet_prefix]
}

# Workload Subnet
resource "azurerm_subnet" "workload" {
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.workload_subnet_prefix]
}

# DMZ Subnet
resource "azurerm_subnet" "dmz" {
  name                 = "snet-dmz"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.hub.name
  address_prefixes     = [var.dmz_subnet_prefix]
}

# ============================================================
# Public IPs
# ============================================================
resource "azurerm_public_ip" "firewall" {
  name                = "${local.pip_name}-fw"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

resource "azurerm_public_ip" "firewall_mgmt" {
  name                = "${local.pip_name}-fw-mgmt"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

# ============================================================
# Firewall Policy (Premium)
# ============================================================
resource "azurerm_firewall_policy" "main" {
  name                     = local.policy_name
  location                 = azurerm_resource_group.main.location
  resource_group_name      = azurerm_resource_group.main.name
  sku                      = var.firewall_sku_tier
  threat_intelligence_mode = var.threat_intel_mode
  tags                     = var.tags

  dns {
    proxy_enabled = var.enable_dns_proxy
    servers       = var.dns_servers
  }

  dynamic "intrusion_detection" {
    for_each = var.enable_idps ? [1] : []
    content {
      mode = var.idps_mode

      signature_overrides {
        id    = "2024897"
        state = "Deny"
      }
      signature_overrides {
        id    = "2024898"
        state = "Deny"
      }

      traffic_bypass {
        name                  = "bypass-internal-monitoring"
        protocol              = "TCP"
        source_addresses      = ["10.0.10.0/24"]
        destination_addresses = ["10.0.10.100"]
        destination_ports     = ["9090", "9100"]
      }
    }
  }

  insights {
    enabled                            = true
    default_log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
    retention_in_days                  = var.log_retention_days
  }
}

# ============================================================
# TLS Inspection Certificate (self-signed for demo)
# ============================================================
resource "azurerm_key_vault" "firewall" {
  count               = var.enable_tls_inspection ? 1 : 0
  name                = "${var.project_name}-kv-tls"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  tenant_id           = var.tenant_id
  sku_name            = "standard"

  purge_protection_enabled   = true
  soft_delete_retention_days = 90
  tags                       = var.tags
}

# ============================================================
# Firewall Policy Rule Collection Groups
# ============================================================

# --- Network Rules ---
resource "azurerm_firewall_policy_rule_collection_group" "network" {
  name               = "rcg-network-rules"
  firewall_policy_id = azurerm_firewall_policy.main.id
  priority           = 200

  network_rule_collection {
    name     = "allow-dns"
    priority = 210
    action   = "Allow"

    rule {
      name                  = "dns-outbound"
      protocols             = ["UDP", "TCP"]
      source_addresses      = ["10.0.0.0/16"]
      destination_addresses = ["168.63.129.16", "8.8.8.8", "8.8.4.4"]
      destination_ports     = ["53"]
    }
  }

  network_rule_collection {
    name     = "allow-ntp"
    priority = 220
    action   = "Allow"

    rule {
      name                  = "ntp-outbound"
      protocols             = ["UDP"]
      source_addresses      = ["10.0.0.0/16"]
      destination_addresses = ["*"]
      destination_ports     = ["123"]
    }
  }

  network_rule_collection {
    name     = "allow-monitoring"
    priority = 230
    action   = "Allow"

    rule {
      name                  = "azure-monitor"
      protocols             = ["TCP"]
      source_addresses      = ["10.0.0.0/16"]
      destination_addresses = ["AzureMonitor"]
      destination_ports     = ["443"]
    }

    rule {
      name                  = "log-analytics"
      protocols             = ["TCP"]
      source_addresses      = ["10.0.0.0/16"]
      destination_addresses = ["AzureLogAnalytics"]
      destination_ports     = ["443"]
    }
  }

  network_rule_collection {
    name     = "allow-internal"
    priority = 240
    action   = "Allow"

    rule {
      name                  = "workload-to-dmz"
      protocols             = ["TCP"]
      source_addresses      = ["10.0.10.0/24"]
      destination_addresses = ["10.0.20.0/24"]
      destination_ports     = ["80", "443", "3306", "5432", "6379"]
    }
  }

  network_rule_collection {
    name     = "deny-high-risk"
    priority = 900
    action   = "Deny"

    rule {
      name                  = "block-tor-exit-nodes"
      protocols             = ["Any"]
      source_addresses      = ["*"]
      destination_addresses = ["TorExitNodes"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "block-crypto-mining"
      protocols             = ["TCP"]
      source_addresses      = ["10.0.0.0/16"]
      destination_addresses = ["*"]
      destination_ports     = ["3333", "4444", "5555", "7777", "8888", "9999"]
    }
  }
}

# --- Application Rules ---
resource "azurerm_firewall_policy_rule_collection_group" "application" {
  name               = "rcg-application-rules"
  firewall_policy_id = azurerm_firewall_policy.main.id
  priority           = 300

  application_rule_collection {
    name     = "allow-azure-services"
    priority = 310
    action   = "Allow"

    rule {
      name = "azure-management"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses  = ["10.0.0.0/16"]
      destination_fqdns = [
        "management.azure.com",
        "login.microsoftonline.com",
        "graph.microsoft.com",
        "*.vault.azure.net"
      ]
    }
  }

  application_rule_collection {
    name     = "allow-updates"
    priority = 320
    action   = "Allow"

    rule {
      name = "os-updates"
      protocols {
        type = "Https"
        port = 443
      }
      protocols {
        type = "Http"
        port = 80
      }
      source_addresses  = ["10.0.0.0/16"]
      destination_fqdns = var.allowed_fqdns
    }
  }

  application_rule_collection {
    name     = "allow-devops"
    priority = 330
    action   = "Allow"

    rule {
      name = "container-registries"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses  = ["10.0.10.0/24"]
      destination_fqdns = [
        "*.azurecr.io",
        "mcr.microsoft.com",
        "*.data.mcr.microsoft.com",
        "registry.hub.docker.com",
        "*.docker.io"
      ]
    }

    rule {
      name = "github-actions"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses  = ["10.0.10.0/24"]
      destination_fqdns = [
        "github.com",
        "*.github.com",
        "*.githubusercontent.com",
        "*.actions.githubusercontent.com",
        "*.pkg.github.com"
      ]
    }
  }

  application_rule_collection {
    name     = "deny-risky-categories"
    priority = 900
    action   = "Deny"

    rule {
      name = "block-categories"
      protocols {
        type = "Https"
        port = 443
      }
      protocols {
        type = "Http"
        port = 80
      }
      source_addresses      = ["10.0.0.0/16"]
      destination_fqdns     = var.blocked_fqdns
    }
  }
}

# --- DNAT Rules ---
resource "azurerm_firewall_policy_rule_collection_group" "dnat" {
  name               = "rcg-dnat-rules"
  firewall_policy_id = azurerm_firewall_policy.main.id
  priority           = 100

  nat_rule_collection {
    name     = "inbound-dnat"
    priority = 110
    action   = "Dnat"

    dynamic "rule" {
      for_each = var.nat_rules
      content {
        name                = rule.value.name
        protocols           = rule.value.protocols
        source_addresses    = rule.value.source_addresses
        destination_address = azurerm_public_ip.firewall.ip_address
        destination_ports   = rule.value.destination_ports
        translated_address  = rule.value.translated_address
        translated_port     = rule.value.translated_port
      }
    }
  }
}

# ============================================================
# Azure Firewall Premium
# ============================================================
resource "azurerm_firewall" "main" {
  name                = local.fw_name
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.firewall_sku_tier
  firewall_policy_id  = azurerm_firewall_policy.main.id
  zones               = ["1", "2", "3"]
  tags                = var.tags

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall.id
  }

  management_ip_configuration {
    name                 = "fw-mgmt-ipconfig"
    subnet_id            = azurerm_subnet.firewall_mgmt.id
    public_ip_address_id = azurerm_public_ip.firewall_mgmt.id
  }
}

# ============================================================
# Route Table (force traffic through firewall)
# ============================================================
resource "azurerm_route_table" "workload" {
  name                = "${local.resource_prefix}-rt-workload"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  route {
    name                   = "default-to-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.main.ip_configuration[0].private_ip_address
  }

  route {
    name                   = "internet-to-firewall"
    address_prefix         = "Internet"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.main.ip_configuration[0].private_ip_address
  }

  tags = var.tags
}

resource "azurerm_subnet_route_table_association" "workload" {
  subnet_id      = azurerm_subnet.workload.id
  route_table_id = azurerm_route_table.workload.id
}

resource "azurerm_subnet_route_table_association" "dmz" {
  subnet_id      = azurerm_subnet.dmz.id
  route_table_id = azurerm_route_table.workload.id
}

# ============================================================
# Diagnostic Settings
# ============================================================
resource "azurerm_monitor_diagnostic_setting" "firewall" {
  name                       = "fw-diagnostics"
  target_resource_id         = azurerm_firewall.main.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  enabled_log {
    category = "AzureFirewallApplicationRule"
  }
  enabled_log {
    category = "AzureFirewallNetworkRule"
  }
  enabled_log {
    category = "AzureFirewallDnsProxy"
  }
  enabled_log {
    category = "AZFWThreatIntel"
  }
  enabled_log {
    category = "AZFWIdpsSignature"
  }
  enabled_log {
    category = "AZFWApplicationRule"
  }
  enabled_log {
    category = "AZFWNetworkRule"
  }

  metric {
    category = "AllMetrics"
    enabled  = true
  }
}

# ============================================================
# Network Security Groups
# ============================================================
resource "azurerm_network_security_group" "workload" {
  name                = "${local.resource_prefix}-nsg-workload"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  security_rule {
    name                       = "deny-direct-internet"
    priority                   = 4096
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }

  tags = var.tags
}

resource "azurerm_subnet_network_security_group_association" "workload" {
  subnet_id                 = azurerm_subnet.workload.id
  network_security_group_id = azurerm_network_security_group.workload.id
}
