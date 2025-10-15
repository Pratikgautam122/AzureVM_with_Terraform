# PRG310 Final Project: Infrastructure as Code with Terraform on Azure

## 1. Project Overview

This project demonstrates how to deploy and configure infrastructure on Microsoft Azure using Terraform as an Infrastructure as Code (IaC) tool. The goal is to provision a Linux virtual machine running a basic Apache web server with a public IP, security rules, and proper network configuration — all defined declaratively in Terraform.

## 2. Objective

- Learn and implement Infrastructure as Code (IaC) principles using Terraform
- Deploy and configure Azure resources programmatically, including:
  - Resource Group
  - Virtual Network
  - Network Security Group
  - Network Interface
  - Public IP
  - Linux Virtual Machine with custom setup
- Understand networking, IP allocation, and VM sizing constraints in Azure for student subscriptions

## 3. Tools Used

- **Terraform** - IaC tool
- **Microsoft Azure** - Cloud platform
- **Azure CLI** - For authentication and subscription management
- **Linux** - Ubuntu 18.04 LTS VM
- **SSH Keys** - For secure VM login

## 4. Time Estimate

| Task | Duration |
|------|----------|
| Planning & design | 1–2 hours |
| Writing Terraform scripts | 3–4 hours |
| Troubleshooting & testing | 2–3 hours |
| Documentation & README | 1 hour |
| **Total** | **~7–10 hours** |

## 5. Deliverables

- `main.tf` — Terraform configuration file for Azure infrastructure
- `README.md` — Project description and setup instructions
- Documentation of issues faced and solutions applied
- Deployed Linux VM running Apache web server accessible via public IP

## 6. Implementation Details

### 6.1 Terraform Resources

| Resource | Purpose | Notes |
|----------|---------|-------|
| `azurerm_resource_group` | Groups all resources together | Location must match allowed Azure region |
| `azurerm_virtual_network` | Provides network space for VM | Address space: 10.0.0.0/16 |
| `azurerm_network_security_group` | Defines firewall rules | Allows HTTP traffic on port 80 from any source |
| `azurerm_public_ip` | Provides static public IP | Needed for VM to be reachable from internet |
| `azurerm_network_interface` | Connects VM to VNet | Uses dynamic private IP allocation for Azure for Students subscription |
| `azurerm_linux_virtual_machine` | Deploys Ubuntu VM | Uses Standard_B2s_v2 size due to region restrictions |

### 6.2 Key Notes & Issues Encountered

**Region restrictions:** Azure for Students enforces policies limiting deployment regions. Changing the VNet location resolved the 403 Forbidden errors.

**IP allocation:**
- NIC private IP must be dynamic for student subscription
- Public IP must be static when using Standard SKU

**VM size:** Standard_B1s was not allowed in East Asia. Updated to Standard_B2s_v2.

**SSH keys:** Used existing local public key (`~/.ssh/id_rsa.pub`) to configure VM login. Terraform injects the key for secure access.

**Custom Data Script:** Automatically installs Apache and sets the homepage. Corrected file path syntax:
```bash
echo "<h1>Hello from Terraform on Azure</h1>" > /var/www/html/index.html
```

## 7. Steps to Deploy

### Step 1: Authenticate to Azure CLI
```bash
az login
az account set --subscription "<subscription_id>"
```

### Step 2: Initialize Terraform
```bash
terraform init
```

### Step 3: Validate the configuration
```bash
terraform validate
```

### Step 4: Plan the deployment
```bash
terraform plan
```

### Step 5: Apply the Terraform script
```bash
terraform apply
```

### Step 6: Access the VM
```bash
ssh azureuser@<public_ip>
```

The Apache server should display a "Hello from Terraform on Azure" page when accessed via browser.

## 8. Documentation Process

1. **Project Setup:** Defined objectives, tools, and expected deliverables
2. **Terraform Script Development:** Created `main.tf` and iteratively added resources
3. **Troubleshooting:** Encountered and resolved:
   - Region and subscription policy restrictions
   - Static vs dynamic IP allocation errors
   - VM size validation errors
   - Syntax errors in custom user script
4. **Testing:** Deployed resources, confirmed network access, Apache installation, and public IP reachability
5. **Final Documentation:** Summarized the entire process, captured lessons learned, and included troubleshooting insights for reproducibility

## 9. Repository Structure

```
terraform-azure-project/
│
├── main.tf             # Terraform configuration
├── README.md           # Project description and instructions
├── .terraform.lock.hcl # Terraform dependency lock file
└── .gitignore          # Ignore Terraform state files
```

## 10. Lessons Learned

- Azure for Students subscriptions have specific limitations on regions, VM sizes, and IP allocation
- Infrastructure as Code enables reproducible and version-controlled infrastructure deployments
- Proper troubleshooting documentation helps resolve similar issues faster in future projects
- Terraform provides a declarative approach to managing cloud resources efficiently

---

**Project completed as part of PRG310 coursework**