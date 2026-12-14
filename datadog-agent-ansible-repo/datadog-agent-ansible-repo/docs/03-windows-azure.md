# 03 - Install Datadog Agent on Azure VM Windows Servers

## Prerequisites
- Azure CLI (`az login`) or Service Principal environment variables (`AZURE_CLIENT_ID`, `AZURE_SECRET`, `AZURE_TENANT`, `AZURE_SUBSCRIPTION_ID`).
- Target Resource Groups configured in `inventories/azure/azure_rm.yml`.

## Step 1: Prepare Azure Windows VMs for WinRM HTTPS
1. In the Azure Network Security Group (NSG), allow inbound TCP `5986` from your Ansible control node (or run Ansible from a VM inside the same VNet / Bastion).
2. Run `scripts/windows/enable-winrm.ps1` using Azure Custom Script Extension or Run Command:
```bash
az vm run-command invoke \
  --resource-group rg-prod-compute \
  --name win-az-01 \
  --command-id RunPowerShellScript \
  --scripts @scripts/windows/enable-winrm.ps1
```

## Step 2: Verify Dynamic Inventory
```bash
ansible-inventory -i inventories/azure/azure_rm.yml --graph
```

## Step 3: Test Connectivity & Deploy
```bash
ansible windows_azure -i inventories/azure/azure_rm.yml -m ansible.windows.win_ping --ask-vault-pass
ansible-playbook -i inventories/azure/azure_rm.yml playbooks/install_windows.yml --limit windows_azure --ask-vault-pass
```
