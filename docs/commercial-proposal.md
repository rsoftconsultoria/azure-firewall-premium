# PROPOSTA COMERCIAL
## Azure Firewall Premium - Infraestrutura de Seguranca Enterprise

---

**De:** Sentinel Agents - Security & Infrastructure Division
**Para:** [Cliente]
**Data:** 11 de Marco de 2026
**Validade:** 30 dias
**Ref:** PROP-2026-SEC-001

---

## 1. RESUMO EXECUTIVO

A Sentinel Agents propoe a implantacao de uma infraestrutura de seguranca de rede enterprise baseada no **Azure Firewall Premium**, oferecendo protecao de nivel militar com IDPS (Intrusion Detection and Prevention), inspecao TLS, filtragem inteligente de URLs e threat intelligence avancada.

Esta solucao substitui ate 4 appliances de seguranca dedicados por uma unica plataforma gerenciada em nuvem, com alta disponibilidade (99.99% SLA) e zero manutencao de hardware.

---

## 2. ESCOPO DO PROJETO

### 2.1 Entregaveis

| # | Entregavel | Descricao |
|---|-----------|-----------|
| 1 | **Infraestrutura como Codigo** | Terraform completo (main.tf, variables.tf, outputs.tf, provider.tf) versionado no GitHub |
| 2 | **Hub VNet Architecture** | VNet hub com 4 subnets: Firewall, Management, Workload, DMZ |
| 3 | **Azure Firewall Premium** | Deployment com Availability Zones (1, 2, 3) para HA |
| 4 | **Firewall Policy** | Politicas Premium com IDPS, Threat Intel, DNS Proxy |
| 5 | **IDPS Configuration** | Intrusion Detection & Prevention com custom signatures |
| 6 | **TLS Inspection** | Inspecao de trafego criptografado com certificados no Key Vault |
| 7 | **Network Rules** | Regras de rede (DNS, NTP, Monitoring, Internal, Block) |
| 8 | **Application Rules** | Regras de aplicacao (Azure, Updates, DevOps, Block Categories) |
| 9 | **DNAT Rules** | Port forwarding para SSH bastion e servicos web |
| 10 | **Route Tables** | UDR forcando trafego via firewall |
| 11 | **NSG Enhancement** | Network Security Groups complementares |
| 12 | **Log Analytics** | Workspace com 90 dias retencao + dashboards |
| 13 | **Diagnostics** | 7 categorias de log habilitadas para full visibility |
| 14 | **Documentacao** | Docs completos: arquitetura, custos, operacao, runbooks |

### 2.2 Features de Seguranca

- **IDPS**: Deteccao e prevencao de intrusao com 67.000+ signatures
- **TLS Inspection**: Inspecao de 100% do trafego HTTPS
- **Threat Intelligence**: Feed Microsoft + custom indicators
- **URL Filtering**: Bloqueio por 58 categorias web
- **FQDN Filtering**: Controle granular por dominio
- **DNS Proxy**: Resolucao centralizada com logging
- **IP Groups**: Organizacao eficiente de regras

---

## 3. CRONOGRAMA

| Fase | Atividades | Duracao |
|------|-----------|---------|
| **Fase 1: Design** | Levantamento, arquitetura, aprovacao | 3 dias |
| **Fase 2: Build** | Desenvolvimento Terraform, testes | 5 dias |
| **Fase 3: Deploy** | Provisioning em staging, validacao | 2 dias |
| **Fase 4: Harden** | Tuning de regras, IDPS, TLS | 3 dias |
| **Fase 5: Go-Live** | Deploy producao, cutover, monitoring | 2 dias |
| **TOTAL** | | **15 dias uteis** |

---

## 4. INVESTIMENTO

### 4.1 Servicos Profissionais (One-Time)

| Item | Valor |
|------|-------|
| Design & Arquitetura | R$ 8.500 |
| Desenvolvimento Terraform (IaC) | R$ 12.000 |
| Deploy & Configuracao | R$ 6.500 |
| Hardening & IDPS Tuning | R$ 7.000 |
| Documentacao & Knowledge Transfer | R$ 4.000 |
| **TOTAL SERVICOS** | **R$ 38.000** |

### 4.2 Custos de Infraestrutura Azure (Mensal)

| Item | Custo Mensal |
|------|-------------|
| Azure Firewall Premium (24x7) | R$ 6.863 |
| Public IPs (2x Standard) | R$ 39 |
| Log Analytics (10GB/mes) | R$ 139 |
| Key Vault (TLS) | R$ 16 |
| **TOTAL INFRA/MES** | **R$ 7.057** |

### 4.3 Suporte Continuado (Opcional)

| Plano | Inclui | Valor Mensal |
|-------|--------|-------------|
| **Essential** | Monitoramento 8x5, atualizacao regras mensal, 4h suporte | R$ 3.500 |
| **Professional** | Monitoramento 24x7, atualizacao semanal, 8h suporte, incident response | R$ 7.500 |
| **Enterprise** | Dedicated engineer, SIEM integration, compliance reports, unlimited suporte | R$ 15.000 |

### 4.4 Resumo de Investimento

| Componente | Ano 1 | Ano 2+ |
|-----------|-------|--------|
| Servicos Profissionais | R$ 38.000 | - |
| Infraestrutura Azure (12 meses) | R$ 84.684 | R$ 84.684 |
| Suporte Essential (12 meses) | R$ 42.000 | R$ 42.000 |
| **TOTAL ANO** | **R$ 164.684** | **R$ 126.684** |

---

## 5. DIFERENCIAIS SENTINEL AGENTS

1. **Automacao IA**: Nossos 18 agentes de IA coordenados pelo Jarvis automatizam deploy, monitoring e incident response
2. **IaC First**: 100% Infrastructure as Code - reproducivel, auditavel, versionado
3. **Multi-Cloud**: Equipe certificada AWS, Azure e GCP
4. **Seguranca by Design**: Shield (QA/CISO agent) valida cada regra contra WCAG, OWASP e CIS Benchmarks
5. **Zero Downtime**: Deploy com Availability Zones e health probes
6. **Compliance Ready**: Logs estruturados prontos para auditoria (SOC2, ISO27001, LGPD)

---

## 6. TERMOS E CONDICOES

- **Pagamento Servicos**: 40% na assinatura, 30% no deploy, 30% no go-live
- **Pagamento Infra**: Direto na subscription Azure do cliente
- **Pagamento Suporte**: Mensal, com fidelidade minima de 6 meses
- **SLA Firewall**: 99.99% (garantido pela Microsoft)
- **SLA Suporte**: 4h para P1, 8h para P2, 24h para P3
- **Propriedade**: Todo codigo Terraform pertence ao cliente apos pagamento
- **Confidencialidade**: NDA incluso no contrato

---

## 7. PROXIMOS PASSOS

1. Aprovacao desta proposta
2. Kick-off meeting (remoto, 1h)
3. Compartilhar acesso a subscription Azure
4. Inicio Fase 1 (Design)

---

**Sentinel Agents** | Security & Infrastructure Division
contato@sentinel-agents.com.br | https://sentinel-agents.com.br
