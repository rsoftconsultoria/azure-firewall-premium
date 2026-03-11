# Azure Firewall Premium - Analise de Custos

## Resumo Executivo
Custo mensal estimado: **R$ 8.450 - R$ 12.200/mes** (USD 1.580 - 2.280/mes)

---

## Detalhamento por Recurso

### 1. Azure Firewall Premium
| Item | Custo/Hora (USD) | Custo/Mes (USD) | Custo/Mes (BRL) |
|------|-------------------|------------------|------------------|
| Deployment (Premium) | $1.75 | $1,277.50 | R$ 6,820 |
| Data Processing (est. 500GB/mes) | $0.016/GB | $8.00 | R$ 42.70 |
| **Subtotal Firewall** | | **$1,285.50** | **R$ 6,862.70** |

### 2. Rede e IPs
| Item | Custo/Mes (USD) | Custo/Mes (BRL) |
|------|------------------|------------------|
| Public IP (Standard) x2 | $7.30 | R$ 38.97 |
| VNet Hub (sem custo) | $0 | R$ 0 |
| Route Table (sem custo) | $0 | R$ 0 |
| **Subtotal Rede** | **$7.30** | **R$ 38.97** |

### 3. Monitoramento
| Item | Custo/Mes (USD) | Custo/Mes (BRL) |
|------|------------------|------------------|
| Log Analytics (est. 10GB/mes) | $26.00 | R$ 138.84 |
| Diagnostic Settings (incluso) | $0 | R$ 0 |
| **Subtotal Monitoramento** | **$26.00** | **R$ 138.84** |

### 4. Seguranca Adicional
| Item | Custo/Mes (USD) | Custo/Mes (BRL) |
|------|------------------|------------------|
| Key Vault (TLS certs) | $3.00 | R$ 16.02 |
| NSG (sem custo) | $0 | R$ 0 |
| **Subtotal Seguranca** | **$3.00** | **R$ 16.02** |

---

## Cenarios de Custo

### Cenario 1: Baseline (500GB trafego/mes)
| Componente | USD/mes | BRL/mes |
|------------|---------|---------|
| Firewall Premium | $1,285.50 | R$ 6,862.70 |
| Rede | $7.30 | R$ 38.97 |
| Monitoramento | $26.00 | R$ 138.84 |
| Seguranca | $3.00 | R$ 16.02 |
| **TOTAL** | **$1,321.80** | **R$ 7,056.53** |

### Cenario 2: Alto Trafego (2TB trafego/mes)
| Componente | USD/mes | BRL/mes |
|------------|---------|---------|
| Firewall Premium | $1,309.50 | R$ 6,990.82 |
| Rede | $7.30 | R$ 38.97 |
| Monitoramento (50GB logs) | $130.00 | R$ 694.20 |
| Seguranca | $3.00 | R$ 16.02 |
| **TOTAL** | **$1,449.80** | **R$ 7,740.01** |

### Cenario 3: Enterprise (5TB trafego, multi-spoke)
| Componente | USD/mes | BRL/mes |
|------------|---------|---------|
| Firewall Premium | $1,357.50 | R$ 7,247.13 |
| Rede (6 IPs) | $21.90 | R$ 116.91 |
| Monitoramento (100GB logs) | $260.00 | R$ 1,388.40 |
| Seguranca | $5.00 | R$ 26.70 |
| Peerings (10) | $50.00 | R$ 267.00 |
| **TOTAL** | **$1,694.40** | **R$ 9,046.14** |

---

## Comparativo: Standard vs Premium

| Feature | Standard | Premium | Diferenca |
|---------|----------|---------|-----------|
| Custo Base/hora | $1.25 | $1.75 | +$0.50/h (+40%) |
| Custo Base/mes | $912.50 | $1,277.50 | +$365/mes |
| IDPS | Nao | Sim | Incluso no Premium |
| TLS Inspection | Nao | Sim | Incluso no Premium |
| URL Filtering por categoria | Nao | Sim | Incluso no Premium |
| Web Categories | Nao | Sim | Incluso no Premium |
| Threat Intel (FQDN) | Basic | Advanced | Incluso no Premium |

**ROI Premium**: O custo adicional de ~R$ 1.950/mes ($365) elimina a necessidade de:
- NGFW separado (~R$ 5.000/mes)
- IDS/IPS dedicado (~R$ 3.000/mes)
- Proxy de filtragem (~R$ 1.500/mes)
- **Economia estimada: R$ 7.550/mes vs solucoes separadas**

---

## Otimizacoes de Custo
1. **Reserved Instance**: 1 ano = -20%, 3 anos = -40% (~R$ 4.100/mes com RI 3 anos)
2. **Dev/Test**: Desligar firewall em ambientes nao-prod (Azure Automation)
3. **Log Sampling**: Reduzir volume de logs com sampling rules
4. **Consolidacao**: Um firewall hub serve multiplos spokes

## Notas
- Cotacao utilizada: USD 1 = BRL 5.34 (Mar/2026)
- Precos da regiao Brazil South (podem variar 10-15% vs East US)
- Custos de transferencia inter-regiao nao incluidos
- Free tier do Log Analytics: primeiros 5GB/mes gratuitos
