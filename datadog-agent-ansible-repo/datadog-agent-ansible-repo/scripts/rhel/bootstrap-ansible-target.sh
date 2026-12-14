#!/usr/bin/env bash
# Run as root on On-Premises RHEL 8/9 servers to prepare for Ansible SSH management.
set -euo pipefail

ANSIBLE_USER="${ANSIBLE_USER:-ansible}"
SSH_PUB_KEY="${1:-}"

if [[ -z "$SSH_PUB_KEY" ]]; then
  echo "Usage: sudo $0 '<ssh-public-key-string>'"
  exit 1
fi

echo "[1/4] Creating user $ANSIBLE_USER..."
id -u "$ANSIBLE_USER" &>/dev/null || useradd -m -s /bin/bash "$ANSIBLE_USER"

echo "[2/4] Configuring SSH authorized_keys..."
mkdir -p "/home/${ANSIBLE_USER}/.ssh"
echo "$SSH_PUB_KEY" >> "/home/${ANSIBLE_USER}/.ssh/authorized_keys"
chmod 700 "/home/${ANSIBLE_USER}/.ssh"
chmod 600 "/home/${ANSIBLE_USER}/.ssh/authorized_keys"
chown -R "${ANSIBLE_USER}:${ANSIBLE_USER}" "/home/${ANSIBLE_USER}/.ssh"

echo "[3/4] Granting passwordless sudo for Ansible..."
echo "${ANSIBLE_USER} ALL=(ALL) NOPASSWD: ALL" > "/etc/sudoers.d/${ANSIBLE_USER}"
chmod 440 "/etc/sudoers.d/${ANSIBLE_USER}"

echo "[4/4] Verifying Python 3 availability..."
dnf install -y python3

echo "RHEL target node ready for Ansible!"
