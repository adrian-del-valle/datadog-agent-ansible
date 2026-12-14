# 04 - Install Datadog Agent on On-Premises RHEL 8/9 Servers

## Prerequisites
- RHEL 8 or RHEL 9 with active Red Hat Subscription or internal mirror for base OS packages.
- SSH access (TCP 22) from the Ansible control node.
- Outbound HTTPS (443) to `yum.datadoghq.com` (for RPM repo) and `app.datadoghq.com` (for telemetry).

## Step 1: Prepare Target RHEL Servers
On each RHEL server, run `scripts/rhel/bootstrap-ansible-target.sh` as `root`:
```bash
sudo ./bootstrap-ansible-target.sh "ssh-ed25519 AAAA... ansible@control"
```

## Step 2: Update Inventory
Add your hosts to `inventories/onprem/hosts.ini` under `[rhel_onprem]`.

## Step 3: Test SSH & Sudo Connectivity
```bash
ansible rhel_onprem -i inventories/onprem/hosts.ini -m ansible.builtin.ping --ask-vault-pass
```

## Step 4: Deploy Datadog Agent
```bash
ansible-playbook -i inventories/onprem/hosts.ini playbooks/install_rhel.yml --limit rhel_onprem --ask-vault-pass
```

## Step 5: Verify on Target Host
```bash
sudo datadog-agent status
```
