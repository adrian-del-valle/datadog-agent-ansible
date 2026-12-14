# 02 - Install Datadog Agent on AWS EC2 Windows Servers

## Prerequisites
- EC2 Windows instances tagged with `Monitoring: datadog` (or adjust `inventories/aws/aws_ec2.yml`).
- AWS CLI / IAM credentials configured on the Ansible control node (`aws sts get-caller-identity`).

## Connection Option A: AWS Systems Manager (SSM) — Recommended
No inbound WinRM/RDP ports or public IPs required.
1. Attach an IAM Instance Profile with `AmazonSSMManagedInstanceCore` to your EC2 instances.
2. Create an S3 bucket for Ansible SSM file staging (e.g., `my-ansible-ssm-staging-bucket`).
3. Install `session-manager-plugin` on the Ansible control node.
4. Uncomment the `aws_ssm` block in `inventories/group_vars/windows_ec2.yml` and set `ansible_host: instance_id` in `inventories/aws/aws_ec2.yml`.

## Connection Option B: WinRM HTTPS over Private IP / VPN
1. Ensure Security Group allows TCP `5986` from the Ansible control node IP.
2. Run `scripts/windows/enable-winrm.ps1` via EC2 UserData at launch.

## Step 1: Verify Dynamic Inventory Discovery
```bash
ansible-inventory -i inventories/aws/aws_ec2.yml --graph
```

## Step 2: Test Connectivity & Deploy
```bash
ansible windows_ec2 -i inventories/aws/aws_ec2.yml -m ansible.windows.win_ping --ask-vault-pass
ansible-playbook -i inventories/aws/aws_ec2.yml playbooks/install_windows.yml --limit windows_ec2 --ask-vault-pass
```

## Step 3: AWS Integration Tip
Enable the **Datadog AWS Integration** in Datadog to automatically pull EC2 tags (`Name`, `Environment`, `InstanceId`) and enable EC2 automuting.
