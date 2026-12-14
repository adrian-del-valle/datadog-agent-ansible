# 01 - Install Datadog Agent on On-Premises Windows Servers

## Prerequisites
- Windows Server 2016, 2019, or 2022.
- Administrator account (local or Active Directory domain account).
- Outbound HTTPS (443) from servers to Datadog intake (`app.datadoghq.com` or your `datadog_site`).

## Step 1: Prepare Target Windows Servers (WinRM HTTPS)
Run `scripts/windows/enable-winrm.ps1` as **Administrator** on each on-prem Windows server (or deploy via GPO):
```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
.\enable-winrm.ps1
```

## Step 2: Update Inventory & Group Vars
Edit `inventories/onprem/hosts.ini`:
```ini
[windows_onprem]
win-onprem-01.corp.local ansible_host=10.10.20.11
```
Review `inventories/group_vars/windows_onprem.yml`:
- For domain-joined servers or Domain Controllers, set `datadog_windows_ddagentuser_name` (e.g., `CORP\ddagentuser`) and `datadog_windows_ddagentuser_password` in `vault.yml`.

## Step 3: Test WinRM Connectivity
```bash
ansible windows_onprem -i inventories/onprem/hosts.ini -m ansible.windows.win_ping --ask-vault-pass
```

## Step 4: Deploy Datadog Agent
```bash
ansible-playbook -i inventories/onprem/hosts.ini playbooks/install_windows.yml --limit windows_onprem --ask-vault-pass
```

## Step 5: Verify
```bash
ansible-playbook -i inventories/onprem/hosts.ini playbooks/verify_agent.yml --limit windows_onprem --ask-vault-pass
```
