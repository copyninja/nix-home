#!/usr/bin/env bash
set -euo pipefail

# One-time setup script to migrate Hermes from /home/vasudev/.hermes
# to an isolated 'hermes' user on a Btrfs subvolume with sbuild unshare support.
#
# Run as root (e.g. `sudo bash setup-hermes-user.sh`).

HERMES_USER="hermes"
HERMES_HOME="/home/hermes"
SOURCE_HERMES_DIR="/home/vasudev/.hermes"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -ne 0 ]]; then
  echo "Error: run this script as root (e.g. sudo $0)" >&2
  exit 1
fi

echo "==> 1. Stopping any running hermes-gateway for vasudev..."
pkill -u vasudev -f "hermes_cli/main.py gateway" || true
sleep 1

echo "==> 2. Creating Btrfs subvolume at ${HERMES_HOME}..."
if [[ ! -e "${HERMES_HOME}" ]]; then
  btrfs subvolume create "${HERMES_HOME}"
else
  echo "    ${HERMES_HOME} already exists, skipping subvolume create."
fi

echo "==> 3. Creating user '${HERMES_USER}'..."
if ! id "${HERMES_USER}" &>/dev/null; then
  adduser --disabled-password --gecos "Hermes Agent" --no-create-home --home "${HERMES_HOME}" "${HERMES_USER}"
fi
chown "${HERMES_USER}:${HERMES_USER}" "${HERMES_HOME}"
chmod 700 "${HERMES_HOME}"

echo "==> 4. Verifying /etc/subuid and /etc/subgid for sbuild --chroot-mode=unshare..."
if ! grep -q "^${HERMES_USER}:" /etc/subuid || ! grep -q "^${HERMES_USER}:" /etc/subgid; then
  echo "Error: ${HERMES_USER} missing from /etc/subuid or /etc/subgid (check /etc/login.defs)." >&2
  exit 1
fi

echo "==> 5. Copying ${SOURCE_HERMES_DIR} -> ${HERMES_HOME}/.hermes..."
if [[ ! -d "${HERMES_HOME}/.hermes" ]]; then
  rsync -aHAX --info=progress2 "${SOURCE_HERMES_DIR}/" "${HERMES_HOME}/.hermes/"
  chown -R "${HERMES_USER}:${HERMES_USER}" "${HERMES_HOME}/.hermes"
  find "${HERMES_HOME}/.hermes/hermes-agent/.hermes/bin" "${HERMES_HOME}/.hermes/installs" \
    -type f \( -name 'hermes*' -o -name 'facts.json' -o -name 'pyvenv.cfg' -o -name 'direct_url.json' -o -name '__editable__*' \) \
    -exec sed -i "s|${SOURCE_HERMES_DIR}|${HERMES_HOME}/.hermes|g" {} +
else
  echo "    ${HERMES_HOME}/.hermes already exists, skipping copy."
fi

echo "==> 6. Granting ACLs for ~/devel and ~/Documents/Debian..."
bash "${SCRIPT_DIR}/grant-work-dir.sh" "/home/vasudev/devel"
bash "${SCRIPT_DIR}/grant-work-dir.sh" "/home/vasudev/Documents/Debian"

echo "==> 7. Installing helper scripts and systemd units..."
install -d -m 0755 /usr/local/lib/hermes
install -m 0755 "${SCRIPT_DIR}/snapshot-hermes.sh" /usr/local/lib/hermes/snapshot-hermes.sh
install -m 0755 "${SCRIPT_DIR}/update-hermes.sh" /usr/local/lib/hermes/update-hermes.sh
install -m 0644 "${SCRIPT_DIR}/hermes-gateway.service" /etc/systemd/system/hermes-gateway.service
install -m 0644 "${SCRIPT_DIR}/hermes-update.service" /etc/systemd/system/hermes-update.service
install -m 0644 "${SCRIPT_DIR}/hermes-update.timer" /etc/systemd/system/hermes-update.timer
systemctl daemon-reload

echo ""
echo "Setup complete! Next manual steps:"
echo "  1. Disable (keep) your vasudev user gateway so both don't poll Telegram:"
echo "     systemctl --user disable --now hermes-gateway.service"
echo "  2. Verify hermes CLI as '${HERMES_USER}':"
echo "     sudo -u ${HERMES_USER} -i env HERMES_HOME=/home/hermes/.hermes /home/hermes/.hermes/hermes-agent/.hermes/bin/hermes --version"
echo "  3. Test sbuild unshare as '${HERMES_USER}':"
echo "     sudo -u ${HERMES_USER} -i bash -c 'id && cat /proc/self/uid_map'"
echo "  4. Start & enable the gateway + weekly update timer:"
echo "     sudo systemctl enable --now hermes-gateway.service hermes-update.timer"
echo "  5. Once verified, remove passwordless sudo from vasudev and archive/remove /home/vasudev/.hermes."
