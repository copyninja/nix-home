#!/usr/bin/env bash
set -euo pipefail

# Create a read-only Btrfs snapshot of /home/hermes for safe backup/rollback.
# Usage: sudo ./snapshot-hermes.sh

HERMES_SUBVOL="/home/hermes"
SNAP_DIR="/home/.hermes-snapshots"
STAMP="$(date +%Y%m%d-%H%M%S)"
SNAP_PATH="${SNAP_DIR}/hermes-${STAMP}"

if [[ $EUID -ne 0 ]]; then
  echo "Error: run as root (e.g. sudo $0)" >&2
  exit 1
fi

mkdir -p "${SNAP_DIR}"
btrfs subvolume snapshot -r "${HERMES_SUBVOL}" "${SNAP_PATH}"
echo "Created read-only snapshot: ${SNAP_PATH}"
