#!/usr/bin/env bash
set -euo pipefail

echo "[1/3] Creating Python virtual environment..."
python3 -m venv .venv
source .venv/bin/activate

echo "[2/3] Installing Python dependencies (Ansible, PyWinRM, AWS boto3, Azure SDK)..."
pip install --upgrade pip
pip install -r requirements.txt

echo "[3/3] Installing Ansible Galaxy collections..."
ansible-galaxy collection install -r requirements.yml --force

echo "Control node setup complete! Activate with: source .venv/bin/activate"
