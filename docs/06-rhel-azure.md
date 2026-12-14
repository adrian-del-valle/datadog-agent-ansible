# 06 - Install Datadog Agent on Azure VM RHEL 8/9 Servers

## Prerequisites
- Azure authentication (`az login` or Service Principal env vars).
- Resource groups listed in `inventories/azure/azure_rm.yml`.
- SSH access (TCP 22) via VNet/VPN/Bastion and matching `ansible_ssh_private_key_file` in `inventories/group_vars/rhel_azure.yml`.

## Step 1: Verify Dynamic Inventory
```bash
ansible-inventory -i inventories/azure/azure_rm.yml --graph
```

## Step 2: Test Connectivity
```bash
ansible rhel_azure -i inventories/azure/azure_rm.yml -m ansible.builtin.ping --ask-vault-pass
```

## Step 3: Deploy Datadog Agent
```bash
ansible-playbook -i inventories/azure/azure_rm.yml playbooks/install_rhel.yml --limit rhel_azure --ask-vault-pass
```
