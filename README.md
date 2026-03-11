# Azure Firewall Premium - Enterprise Security

Infraestrutura de seguranca de rede enterprise gerenciada via Terraform.

## Arquitetura

```
Internet
    |
[Azure Firewall Premium]
    |-- IDPS (67K+ signatures)
    |-- TLS Inspection
    |-- Threat Intelligence
    |-- URL Filtering
    |
Hub VNet (10.0.0.0/16)
    |
    |-- AzureFirewallSubnet (10.0.1.0/26)
    |-- ManagementSubnet (10.0.2.0/26)
    |-- Workload Subnet (10.0.10.0/24)
    |-- DMZ Subnet (10.0.20.0/24)
    |
[Route Tables] -> Force all traffic through FW
```

## Features

- Azure Firewall Premium SKU com Availability Zones
- IDPS em modo Deny com custom signatures
- TLS Inspection via Key Vault certificates
- Threat Intelligence (Alert + Deny)
- Network Rules (DNS, NTP, Monitoring, Internal)
- Application Rules (Azure, Updates, DevOps, Blocked Categories)
- DNAT Rules (SSH Bastion, HTTPS Web, HTTPS API)
- Full diagnostic logging (7 categories) to Log Analytics
- NSG complementar para workload subnet

## Quick Start

```bash
cd terraform/
terraform init
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

## Custos Estimados

| Componente | Mensal (BRL) |
|-----------|-------------|
| Firewall Premium | R$ 6.863 |
| Public IPs | R$ 39 |
| Log Analytics | R$ 139 |
| Key Vault | R$ 16 |
| **Total** | **R$ 7.057** |

## Documentacao

- [Analise de Custos](docs/cost-analysis.md)
- [Proposta Comercial](docs/commercial-proposal.md)

## Requisitos

- Terraform >= 1.5.0
- Azure Provider >= 3.90
- Azure Subscription com permissoes de Owner/Contributor

---

Managed by [Sentinel Agents](https://sentinel-agents.com.br) | Infrastructure Division
