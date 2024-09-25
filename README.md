# Enterprise Disaster Recovery: Microsoft Azure ASR + FortiGate + Cisco Failover

Multi-site Business Continuity & Disaster Recovery blueprint connecting **On-Premises Hyper-V / Active Directory**, **Microsoft Azure Recovery Services Vault (ASR & Immutable Backups)**, **Fortinet FortiGate Dual-Site BGP IPsec Failover**, and **Cisco Core Route Cutover**.

A DR plan that restores VMs in Azure without automatically rerouting branch offices over FortiGate and Cisco leaves users staring at timeouts. This repo pairs the Microsoft DR automation with deterministic BGP/OSPF failover configs so branches reach recovered workloads in Azure seamlessly.

## Reference Architecture

![Enterprise DR Architecture](docs/images/architecture.png)

## Implementation Workflow

![DR Failover Workflow](docs/images/deployment-flow.png)

## Repository Structure

```text
enterprise-dr-azure-asr-fortigate-cisco-failover/
├── microsoft-dr-azure/
│   ├── recovery-vault-dr.bicep              # Azure Recovery Services Vault + Soft-Delete + Isolated DR VNet
│   ├── Test-DRReplicationAndDCs.ps1         # Audits Hyper-V Replica health & DR Domain Controller replication
│   └── Update-InternalDNSForDRCutover.ps1   # Automated DNS A-record cutover (TTL 300s) for Tier-1 apps
├── fortinet-fortigate/
│   └── branch-dual-hub-bgp-failover.conf    # Branch FortiGate prefers HQ, fails over to Azure DR via BGP
├── cisco-networking/
│   └── hq-and-branch-dr-routing.cfg         # Cisco Core OSPF/BGP timers tuned for fast DR convergence
└── docs/
    ├── deployment-guide.md
    └── verification-and-troubleshooting.md
```


## Practical Notes

- Pre-stage a secondary Domain Controller VM running continuously in the Azure DR VNet rather than failing over an on-prem DC via ASR; this prevents USN rollback issues during emergency cutovers.

## Real-World Enterprise Context (Saudi Arabia & Egypt)

End-to-end multi-vendor enterprise blueprint integrating Microsoft (Azure / Entra ID / AD CS / Intune / M365) with Fortinet FortiGate HA perimeter/SD-WAN and Cisco Catalyst/Edge switching & routing—reflecting real KSA & Egypt corporate infrastructure.

## Prerequisites & Target Environment

| Requirement | Specification |
|---|---|
| **Microsoft Stack** | Azure Subscription (UAE North/West Europe), Entra ID P1/P2, Windows Server 2022 AD/NPS/PKI |
| **Fortinet Stack** | FortiGate HA pair (FortiOS 7.2/7.4) with SD-WAN, IPsec, SAML/LDAPS/FSSO |
| **Cisco Stack** | Cisco Catalyst 9500/9300 (IOS-XE 17.9+) for Core OSPF/HSRP, 802.1X NAC, QoS, L2 Security |
| **Ports** | TCP 443 (Azure/SAML), UDP 500/4500 (IPsec), TCP 179 (BGP), TCP 636 (LDAPS), UDP 1812/1813 (RADIUS) |

## Quick-Start Implementation Steps

1. **Clone & Review Parameters:**
   ```bash
   git clone https://github.com/Eng-WaleedHassan/enterprise-dr-azure-asr-fortigate-cisco-failover.git
   cd enterprise-dr-azure-asr-fortigate-cisco-failover
   ```
2. **Validate & Deploy Azure Infrastructure (Bicep):**
   ```bash
   az deployment group what-if --resource-group rg-prod-mena-01 --template-file microsoft-dr-azure/recovery-vault-dr.bicep
   az deployment group create  --resource-group rg-prod-mena-01 --template-file microsoft-dr-azure/recovery-vault-dr.bicep
   ```
3. **Stage & Apply Network/Firewall Configurations:**
   Take a full configuration backup first, update site IPs/ASNs/PSKs in `cisco-networking/hq-and-branch-dr-routing.cfg`, `fortinet-fortigate/branch-dual-hub-bgp-failover.conf`, and apply during the Friday 02:00–05:00 maintenance window.
4. **Run PowerShell Automation & Compliance Audits:**
   ```powershell
   .\microsoft-dr-azure\Test-DRReplicationAndDCs.ps1
   .\microsoft-dr-azure\Update-InternalDNSForDRCutover.ps1
   ```

## Post-Deployment Verification Commands

```bash
Azure/Windows: Verify Bicep what-if/deployment, AD/Entra sync, and PowerShell audit scripts
FortiGate: get router info bgp summary && diagnose vpn ike gateway list && diagnose sys sdwan health-check
Cisco: show ip ospf neighbor && show authentication sessions && show policy-map interface
```

## KSA & Egypt Multi-Site Topology & IP Plan

![enterprise-dr-azure-asr-fortigate-cisco-failover Topology](docs/images/topology-and-matrix.png)

## Enterprise IP Addressing & VLAN Allocation Plan (KSA & Egypt)

| Site / Segment | Subnet / CIDR | VLAN | Purpose & Security Zone |
|---|---|---|---|
| **Riyadh HQ — Core Servers & AD** | `10.10.10.0/24` | VLAN 10 | Domain Controllers, AD CS PKI, DNS/DHCP, Management |
| **Riyadh HQ — ERP & App Tier** | `10.10.20.0/24` | VLAN 20 | SQL Always On, VMware vCenter, ERP/SharePoint/RDS |
| **Riyadh HQ — Backup & Storage** | `10.10.30.0/24` | VLAN 30 | Veeam v12 Hardened Linux Immutable Repo, iSCSI/vSAN |
| **Cairo Operations / DR Site** | `10.20.10.0/24` | VLAN 10 | Cairo Local DC, Branch File Sync, Secondary Firewall |
| **Regional Branches (Jeddah/Dammam/Alex)** | `10.30.0.0/16` | VLAN 40 | Branch Users, POS/Kiosk, Branch Switching & Wi-Fi |
| **Azure UAE North Hub & Spokes** | `10.100.0.0/16` | Cloud VNet | GatewaySubnet, Azure Firewall, Private Endpoints, AVD |
| **Isolated OT / Medical IoT / Quarantine** | `10.90.0.0/24` | VLAN 90/999 | Zero-Trust Isolated Zone (No Direct Internet Egress) |


## Notion Workspace Integration

Import the bundled `notion/` folder (`notion/Notion-Project-Hub.md` + `notion/implementation-tasks.csv`) directly into **Notion** (*Settings → Import → Markdown & CSV*) for an interactive project hub and task board.

## Author, Services & Direct Contact

**Waleed Abdel Wanis Hassan Hassanin** — *Senior IT Infrastructure & Systems Engineer | Founder of ServaSpace*  
12+ years of hands-on enterprise experience across **Saudi Arabia (Riyadh — Council of Cooperative Societies, 2015–2024; Al Sabiqat Technical Consultant, 2024–Present)** and **Egypt (Cairo — Independent Senior Consultant & Founder of ServaSpace)**.

- **Personal CV & Portfolio Website:** [https://waleedhassan.servaspace.com](https://waleedhassan.servaspace.com) *(Official ATS Executive CV & PDF)*
- **Enterprise IT & Cloud Services:** [https://servaspace.com](https://servaspace.com)
- **WhatsApp (Primary):** [+20 103 7777 823](https://wa.me/201037777823)
- **WhatsApp (Secondary):** [+20 155 44 82 882](https://wa.me/201554482882)
- **LinkedIn:** [https://www.linkedin.com/in/Eng-WaleedHassan](https://www.linkedin.com/in/Eng-WaleedHassan)
- **GitHub:** [https://github.com/Eng-WaleedHassan](https://github.com/Eng-WaleedHassan)
- **Email:** [eng.waleedhassan12@gmail.com](mailto:eng.waleedhassan12@gmail.com)
- **Certifications:** Fortinet NSE 4 FortiOS (2026) | Microsoft SC-300, AZ-104, MD-102 (2026) | Cisco CCNP Enterprise | MCSE (Cloud, Productivity, SharePoint, Server) | MCSA | Veeam & VMware Enterprise Specialist
