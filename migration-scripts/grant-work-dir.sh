#!/usr/bin/env bash
set -euo pipefail

# Grant or revoke 'hermes' user access to a directory under /home/vasudev.
# Sets traverse-only (--x) on intermediate parent directories under /home/vasudev
# so hermes cannot list /home/vasudev or read unrelated files, and grants rwX +
# default ACLs on the target directory.
#
# Usage:
#   sudo ./grant-work-dir.sh /home/vasudev/Documents/Debian
#   sudo ./grant-work-dir.sh --revoke /home/vasudev/Documents/Debian

HERMES_USER="hermes"
REVOKE=false

if [[ "${1:-}" == "--revoke" ]]; then
  REVOKE=true
  shift
fi

TARGET="${1:-}"
if [[ -z "${TARGET}" || ! -d "${TARGET}" ]]; then
  echo "Usage: sudo $0 [--revoke] <directory>" >&2
  exit 1
fi

if [[ $EUID -ne 0 ]]; then
  echo "Error: run as root (e.g. sudo $0 $*)" >&2
  exit 1
fi

TARGET="$(realpath "${TARGET}")"

if [[ "${REVOKE}" == "true" ]]; then
  setfacl -R -x "u:${HERMES_USER}" "${TARGET}"
  setfacl -R -k "${TARGET}"
  echo "Revoked ${HERMES_USER} ACL access on ${TARGET}"
  exit 0
fi

# Ensure traverse-only (--x) on intermediate parent directories under /home/vasudev
if [[ "${TARGET}" == /home/vasudev/* ]]; then
  rel="${TARGET#/home/vasudev/}"
  curr="/home/vasudev"
  setfacl -m "u:${HERMES_USER}:--x" "${curr}"
  IFS='/' read -ra parts <<< "${rel}"
  for ((i = 0; i < ${#parts[@]} - 1; i++)); do
    curr="${curr}/${parts[$i]}"
    setfacl -m "u:${HERMES_USER}:--x" "${curr}"
  done
fi

# Grant recursive rwX + default ACLs for newly created files/dirs
setfacl -R -m "u:${HERMES_USER}:rwX" "${TARGET}"
setfacl -R -d -m "u:${HERMES_USER}:rwX,u:vasudev:rwX" "${TARGET}"

echo "Granted ${HERMES_USER} rwX access (with default ACLs) on ${TARGET}"
