# 07 - Troubleshooting & Verification

## Verification Commands
- **RHEL**: `sudo datadog-agent status` and `sudo datadog-agent health`
- **Windows (PowerShell)**: `& "C:\Program Files\Datadog\Datadog Agent\bin\agent.exe" status`

## Common Issues

### 1. Windows WinRM `401 Unauthorized` or SSL Certificate Errors
- Confirm `ansible_winrm_server_cert_validation: ignore` is set when using self-signed certificates.
- For AD domain accounts, switch `ansible_winrm_transport: kerberos` and ensure `krb5` is configured on the control node, or use `ntlm` with a local administrator.

### 2. Windows Domain Controller `ddagentuser` Error
- On AD Domain Controllers, `datadog_windows_ddagentuser_name` and `datadog_windows_ddagentuser_password` **must** be provided, and the password cannot contain `;`.

### 3. RHEL `yum.datadoghq.com` GPG / Repo Errors Behind Proxy
- Set `http_proxy` / `https_proxy` in `datadog_config.proxy` inside `all.yml` and configure DNF proxy settings.

### 4. Uninstalling the Agent
```bash
ansible-playbook -i <INVENTORY> playbooks/uninstall_agent.yml --ask-vault-pass
```
