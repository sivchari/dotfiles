#!/bin/bash
# Back up Raycast settings into the repo as configs/raycast/Raycast.rayconfig.
#
# Raycast has no headless export, so this is two steps:
#   1. No .rayconfig newer than the repo copy -> open Raycast's export command
#      and exit; export manually, then run this script again.
#   2. A fresh export exists in ~/Downloads -> copy it into the repo.
#
# Export with an empty passphrase. Since schema v3 (RAYCFG3 header) the file
# is an encrypted container even then, so it cannot be diffed; importing it
# just asks for the empty passphrase. Extension preferences may contain API
# keys, which the encryption keeps out of plain sight but not out of the repo.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${REPO_DIR}/configs/raycast/Raycast.rayconfig"
EXPORT_DEEPLINK="raycast://extensions/raycast/raycast/export-settings-data"

latest=""
for candidate in "${HOME}/Downloads"/*.rayconfig; do
  [ -e "${candidate}" ] || continue
  if [ -z "${latest}" ] || [ "${candidate}" -nt "${latest}" ]; then
    latest="${candidate}"
  fi
done

if [ -z "${latest}" ] || { [ -e "${DEST}" ] && [ "${DEST}" -nt "${latest}" ]; }; then
  echo "No new export found in ~/Downloads. Opening Raycast's export command..."
  echo "Export with an EMPTY passphrase, then re-run this script."
  open "${EXPORT_DEEPLINK}"
  exit 0
fi

cp "${latest}" "${DEST}"
echo "Saved ${latest}"
echo "  -> ${DEST}"
