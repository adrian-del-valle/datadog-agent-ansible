# 00 - Prerequisites & Ansible Control Node Setup

## 1. Control Node Requirements
- **OS**: Linux (RHEL 8/9, Ubuntu 22.04/24.04) or macOS
- **Python**: 3.10+
- **Ansible**: 2.10+ (Ansible Core 2.15+ / Ansible 9+ recommended)
- **Outbound Network**:
  - Control node needs HTTPS (443) to `galaxy.ansible.com` (for collections) and target clouds/servers.
  - Managed servers need outbound HTTPS (443) to Datadog intake (`app.datadoghq.com`, `logs.browser-intake-datadoghq.com`, etc., depending on `datadog_site`).

## 2. Bootstrap Control Node
```bash
./scripts/setup-control-node.sh
source .venv/bin/activate
```

Verify installed collections:
```bash
ansible-galaxy collection list
```
You should see `datadog.dd`, `ansible.windows`, `community.windows`, `amazon.aws`, `community.aws`, `azure.azcollection`, and `ansible.posix`.

## 3. Configure Secrets Safely with Ansible Vault
```bash
cp inventories/group_vars/all.yml.example inventories/group_vars/all.yml
cp inventories/group_vars/vault.yml.example inventories/group_vars/vault.yml
ansible-vault encrypt inventories/group_vars/vault.yml
ansible-vault edit inventories/group_vars/vault.yml
```
