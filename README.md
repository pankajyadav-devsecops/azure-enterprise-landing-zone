# Azure Enterprise Landing Zone (Terraform & Bicep)

[![Terraform](https://img.shields.io/badge/Terraform-%3E%3D1.6-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Bicep](https://img.shields.io/badge/Azure%20Bicep-Modular%20IaC-0078D4?style=for-the-badge&logo=microsoftazure&logoColor=white)](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
[![Zero Trust](https://img.shields.io/badge/Security-Zero%20Trust%20Hub--Spoke-00C853?style=for-the-badge&logo=shield&logoColor=white)](#architecture-overview)
[![License: MIT](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge)](LICENSE)

Production-ready **Azure Enterprise-Scale Landing Zone** implementing Cloud Adoption Framework (CAF) management group hierarchy, Hub-and-Spoke Zero Trust networking, centralized Azure Firewall egress inspection, Private DNS integration, and multi-environment isolation (`dev`, `uat`, `prod`) using modular **Terraform** and **Azure Bicep**.

---

## Architecture Overview

```mermaid
flowchart TB
    Root["Tenant Root Group"] --> Org["Enterprise Root Management Group"]
    Org --> Platform["Platform MG"]
    Org --> LandingZones["Landing Zones MG"]
    Org --> Sandbox["Sandbox MG"]

    Platform --> Identity["Identity Subscription<br/>Microsoft Entra ID & AD DS"]
    Platform --> Management["Management Subscription<br/>Log Analytics & Defender"]
    Platform --> Connectivity["Connectivity Subscription<br/>Hub VNet + Azure Firewall + Bastion"]

    LandingZones --> Corp["Corp MG<br/>Internal Spoke Workloads"]
    LandingZones --> Online["Online MG<br/>Internet-Facing Workloads"]

    Connectivity <-->|"VNet Peering + UDR 0.0.0.0/0"| DevSpoke["Dev Spoke VNet<br/>10.10.0.0/16"]
    Connectivity <-->|"VNet Peering + UDR 0.0.0.0/0"| UatSpoke["UAT Spoke VNet<br/>10.20.0.0/16"]
    Connectivity <-->|"VNet Peering + UDR 0.0.0.0/0"| ProdSpoke["Prod Spoke VNet<br/>10.30.0.0/16"]

    DevSpoke --> KeyVault["Key Vault + Private Endpoint"]
    UatSpoke --> KeyVault
    ProdSpoke --> KeyVault
    ProdSpoke --> Management
```

---

## Repository Structure

```text
azure-enterprise-landing-zone/
├── modules/
│   ├── management-groups/      # CAF Management Group hierarchy
│   ├── hub-network/            # Hub VNet, Azure Firewall, Bastion, Gateway Subnet, Private DNS
│   ├── spoke-workload/         # Spoke VNet, NSGs, UDR forced tunneling, Hub peering
│   ├── security-baseline/      # Key Vault RBAC, Log Analytics, Defender for Cloud
│   └── bicep/                  # Native Azure Bicep Hub-Spoke template
├── environments/
│   ├── dev/                    # Non-prod development landing zone
│   ├── uat/                    # Pre-production staging landing zone
│   └── prod/                   # Production landing zone with DDoS & strict firewalling
├── .gitignore
├── LICENSE
└── README.md
```

---

## Module Catalog

| Module | Purpose | Key Azure Resources |
| :--- | :--- | :--- |
| `management-groups` | Enforces enterprise governance & policy inheritance boundaries | `azurerm_management_group` |
| `hub-network` | Central connectivity hub with inspected ingress/egress | `azurerm_virtual_network`, `azurerm_firewall`, `azurerm_bastion_host`, `azurerm_private_dns_zone` |
| `spoke-workload` | Isolated workload spokes forced-tunneled through Hub Firewall | `azurerm_virtual_network`, `azurerm_virtual_network_peering`, `azurerm_route_table`, `azurerm_network_security_group` |
| `security-baseline` | Centralized telemetry, secrets governance, and threat protection | `azurerm_log_analytics_workspace`, `azurerm_key_vault`, `azurerm_security_center_subscription_pricing` |
| `bicep` | ARM-native Bicep implementation for Azure-first teams | `Microsoft.Network/virtualNetworks`, `Microsoft.Network/azureFirewalls` |

---

## Quick Start

### 1. Configure Environment Variables
Never commit real `.tfvars` files. Copy the example template in your target environment:

```bash
cd environments/prod
cp terraform.tfvars.example terraform.tfvars
```

### 2. Initialize & Validate Terraform

```bash
terraform init -backend-config="resource_group_name=rg-tfstate-prod" \
               -backend-config="storage_account_name=sttfstateprod01" \
               -backend-config="container_name=tfstate" \
               -backend-config="key=prod.landingzone.tfstate"

terraform fmt -check -recursive
terraform validate
terraform plan -var-file="terraform.tfvars" -out=tfplan
```

### 3. Deploy Bicep Hub-Spoke Baseline (Alternative)

```bash
az deployment sub what-if \
  --location centralindia \
  --template-file modules/bicep/hub-spoke-core.bicep \
  --parameters environment=prod hubAddressPrefix=10.0.0.0/16
```

---

## Security & State Hygiene

- Remote state stored in encrypted Azure Storage (`azurerm` backend) with blob versioning and soft delete.
- `.tfstate`, `.terraform/`, and sensitive `.tfvars` files are strictly excluded via `.gitignore`.
- All spoke traffic is forced through Azure Firewall via User Defined Routes (`0.0.0.0/0` -> `VirtualAppliance`).
- PaaS endpoints (Key Vault, Storage) use Private Endpoints and disable public network access in `prod`.
