#!/usr/bin/env bash
# Deploy Cloudflare Tunnel to k3s cluster
# This script loads .env variables and runs the Ansible playbook

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ENV_FILE="${PROJECT_ROOT}/.env"
PLAYBOOK="${PROJECT_ROOT}/ansible/playbooks/deploy_cloudflare_tunnel.yml"

# Check if .env file exists
if [[ ! -f "${ENV_FILE}" ]]; then
    echo "Error: .env file not found at ${ENV_FILE}"
    echo "Please create .env with your Cloudflare credentials:"
    echo "  CF_ACCOUNT_ID=..."
    echo "  CF_API_TOKEN=..."
    echo "  CF_ZONE_ID=..."
    echo "  CF_DOMAIN=..."
    echo "  TUNNEL_NAME=..."
    exit 1
fi

# Load environment variables
set -a
# shellcheck disable=SC1090
source "${ENV_FILE}"
set +a

# Verify required variables
required_vars=("CF_ACCOUNT_ID" "CF_API_TOKEN" "CF_ZONE_ID" "CF_DOMAIN" "TUNNEL_NAME")
for var in "${required_vars[@]}"; do
    if [[ -z "${!var:-}" ]]; then
        echo "Error: ${var} is not set in ${ENV_FILE}"
        exit 1
    fi
done

echo "==> Deploying Cloudflare Tunnel: ${TUNNEL_NAME}"
echo "==> Domain: ${CF_DOMAIN}"
echo ""

# Run the Ansible playbook
cd "${PROJECT_ROOT}/ansible"
ansible-playbook "${PLAYBOOK}" "$@"

echo ""
echo "==> Cloudflare Tunnel deployment complete!"
echo "==> To check status: ssh controlplane 'sudo systemctl status cloudflared'"
