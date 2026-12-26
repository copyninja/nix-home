#!/usr/bin/env bash
set -euo pipefail

# Automated Hermes update helper (intended to be run by hermes-update.service).
# 1. Takes a read-only Btrfs snapshot of /home/hermes
# 2. Runs `hermes update` unprivileged as the 'hermes' user
# 3. Restarts hermes-gateway.service

HERMES_USER="hermes"
HERMES_BIN="/home/hermes/.hermes/hermes-agent/.hermes/bin/hermes"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -ne 0 ]]; then
  echo "Error: run as root (or via hermes-update.service)" >&2
  exit 1
fi

echo "==> Creating pre-update Btrfs snapshot..."
"${SCRIPT_DIR}/snapshot-hermes.sh"

echo "==> Running hermes update as '${HERMES_USER}'..."
runuser -u "${HERMES_USER}" -- env \
  HOME=/home/hermes \
  HERMES_HOME=/home/hermes/.hermes \
  "${HERMES_BIN}" update

echo "==> Restarting hermes-gateway.service..."
systemctl restart hermes-gateway.service
