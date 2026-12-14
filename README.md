# Datadog Agent Deployment with Ansible (Multi-Cloud & On-Premises)

Production-ready Ansible repository for installing, configuring, and verifying the **Datadog Agent (v7)** across **Windows Server** and **Red Hat Enterprise Linux (RHEL 8/9)** in six environments:

| OS | Environment | Connection Method | Inventory Type | Guide |
| :--- | :--- | :--- | :--- | :--- |
| **Windows Server** | On-Premises | WinRM (HTTPS / CredSSP / Kerberos) | Static (`hosts.ini`) | [On-Prem Windows](docs/01-windows-onprem.md) |
| **Windows Server** | AWS EC2 | AWS SSM (`aws_ssm`) or WinRM | Dynamic (`aws_ec2.yml`) | [AWS EC2 Windows](docs/02-windows-ec2.md) |
| **Windows Server** | Azure VM | WinRM HTTPS (NSG / Key Vault) | Dynamic (`azure_rm.yml`) | [Azure VM Windows](docs/03-windows-azure.md) |
| **RHEL 8 / 9** | On-Premises | SSH | Static (`hosts.ini`) | [On-Prem RHEL](docs/04-rhel-onprem.md) |
| **RHEL 8 / 9** | AWS EC2 | SSH or AWS SSM (`aws_ssm`) | Dynamic (`aws_ec2.yml`) | [AWS EC2 RHEL](docs/05-rhel-ec2.md) |
| **RHEL 8 / 9** | Azure VM | SSH | Dynamic (`azure_rm.yml`) | [Azure VM RHEL](docs/06-rhel-azure.md) |

---

## Architecture Overview

```mermaid
flowchart LR
    AC["Ansible Control Node<br/>(datadog.dd + ansible.windows + aws/azure)"]
    AC -->|WinRM HTTPS / Kerberos| W_OP["On-Prem Windows"]
    AC -->|AWS SSM / WinRM| W_EC2["EC2 Windows"]
    AC -->|WinRM HTTPS| W_AZ["Azure VM Windows"]
    AC -->|SSH| R_OP["On-Prem RHEL"]
    AC -->|SSH / AWS SSM| R_EC2["EC2 RHEL"]
    AC -->|SSH| R_AZ["Azure VM RHEL"]

    W_OP & W_EC2 & W_AZ & R_OP & R_EC2 & R_AZ -->|HTTPS 443| DD["Datadog Intake<br/>(datadoghq.com / eu / us3 / us5)"]
```

---

## Repository Structure

```text
.
├── .github/workflows/ansible-lint.yml   # CI linting for YAML & Ansible
├── .gitignore                           # Prevents committing secrets/vault keys
├── LICENSE                              # MIT License
├── README.md
├── ansible.cfg                          # Control node defaults & inventory plugins
├── requirements.yml                     # Ansible Galaxy collections (datadog.dd, etc.)
├── requirements.txt                     # Python packages (ansible, pywinrm, boto3, azure)
├── docs/                                # Step-by-step guides for all 6 environments
│   ├── 00-prerequisites-and-control-node.md
│   ├── 01-windows-onprem.md
│   ├── 02-windows-ec2.md
│   ├── 03-windows-azure.md
│   ├── 04-rhel-onprem.md
│   ├── 05-rhel-ec2.md
│   ├── 06-rhel-azure.md
│   └── 07-troubleshooting-and-verification.md
├── inventories/
│   ├── onprem/hosts.ini                 # Static inventory for On-Prem servers
│   ├── aws/aws_ec2.yml                  # AWS EC2 dynamic inventory
│   ├── azure/azure_rm.yml               # Azure VM dynamic inventory
│   └── group_vars/
│       ├── all.yml.example              # Shared Datadog Agent configuration
│       ├── vault.yml.example            # Encrypted secrets template
│       ├── windows_onprem.yml
│       ├── windows_ec2.yml
│       ├── windows_azure.yml
│       ├── rhel_onprem.yml
│       ├── rhel_ec2.yml
│       └── rhel_azure.yml
├── playbooks/
│   ├── site.yml                         # Deploy across all Windows & RHEL hosts
│   ├── install_windows.yml              # Windows-only deployment
│   ├── install_rhel.yml                 # RHEL-only deployment
│   ├── verify_agent.yml                 # Health & status verification
│   └── uninstall_agent.yml              # Clean Agent removal
├── templates/
│   ├── datadog_windows.yaml.j2          # Reference Windows datadog.yaml
│   ├── datadog_rhel.yaml.j2             # Reference RHEL datadog.yaml
│   ├── win_event_log_conf.yaml.j2       # Windows Event Log integration template
│   └── rhel_system_logs_conf.yaml.j2    # RHEL syslog/secure log integration template
└── scripts/
    ├── setup-control-node.sh            # Control node bootstrap
    ├── windows/enable-winrm.ps1         # Target prep for Windows WinRM HTTPS
    └── rhel/bootstrap-ansible-target.sh # Target prep for On-Prem RHEL
```

---

## Quick Start

### 1. Set Up the Control Node
```bash
git clone https://github.com/<YOUR_GITHUB_USERNAME>/datadog-agent-ansible.git
cd datadog-agent-ansible
chmod +x scripts/setup-control-node.sh
./scripts/setup-control-node.sh
```

### 2. Configure Variables & Secrets (Never Commit Plaintext Keys)
```bash
cp inventories/group_vars/all.yml.example inventories/group_vars/all.yml
cp inventories/group_vars/vault.yml.example inventories/group_vars/vault.yml

# Encrypt vault.yml before adding your Datadog API key and passwords
ansible-vault encrypt inventories/group_vars/vault.yml
ansible-vault edit inventories/group_vars/vault.yml
```

### 3. Run Playbooks

**On-Premises (Windows & RHEL):**
```bash
ansible-playbook -i inventories/onprem/hosts.ini playbooks/site.yml --ask-vault-pass
```

**AWS EC2 (Dynamic Inventory):**
```bash
ansible-playbook -i inventories/aws/aws_ec2.yml playbooks/site.yml --ask-vault-pass
```

**Azure VMs (Dynamic Inventory):**
```bash
ansible-playbook -i inventories/azure/azure_rm.yml playbooks/site.yml --ask-vault-pass
```

**Verify Agent Status Across All Hosts:**
```bash
ansible-playbook -i inventories/onprem/hosts.ini playbooks/verify_agent.yml --ask-vault-pass
```

---

## Security Notice for Public Repositories
- `.gitignore` excludes `vault.yml`, `.vault_pass`, `.env`, `*.pem`, and `*.key`.
- Always use `ansible-vault` or external secret stores (AWS Secrets Manager / Azure Key Vault) for `datadog_api_key` and service account credentials.
- Never commit unencrypted API keys to a public GitHub repository.
