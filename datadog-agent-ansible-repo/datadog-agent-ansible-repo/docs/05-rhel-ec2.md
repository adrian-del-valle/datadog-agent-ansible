# 05 - Install Datadog Agent on AWS EC2 RHEL 8/9 Servers

## Prerequisites
- EC2 RHEL 8/9 instances tagged with `Monitoring: datadog`.
- SSH key (`~/.ssh/aws-ec2-key.pem`) with TCP 22 allowed from control node, **OR** AWS SSM (`AmazonSSMManagedInstanceCore` IAM role).

## Step 1: Verify Dynamic Inventory
```bash
ansible-inventory -i inventories/aws/aws_ec2.yml --graph
```

## Step 2: Test Connectivity
```bash
ansible rhel_ec2 -i inventories/aws/aws_ec2.yml -m ansible.builtin.ping --ask-vault-pass
```

## Step 3: Deploy Datadog Agent
```bash
ansible-playbook -i inventories/aws/aws_ec2.yml playbooks/install_rhel.yml --limit rhel_ec2 --ask-vault-pass
```
