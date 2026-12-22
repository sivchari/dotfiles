#!/bin/bash
# Clone every repository saved by hack/ghq_list.sh to the same path.
set -euo pipefail

LIST="${HOME}/.config/dotfiles/ghq_list.txt"

if [ ! -f "${LIST}" ]; then
  echo "error: ${LIST} not found. Run 'make repos-save' on the old machine and copy the file here." >&2
  exit 1
fi

ROOT="$(ghq root)"
failed=0
while IFS=$'\t' read -r repo url; do
  [ -n "$repo" ] || continue
  [ ! -e "${ROOT}/${repo}" ] || continue
  # </dev/null keeps git from eating the rest of the list. One unreachable
  # repository must not stop the others.
  if ! git clone "$url" "${ROOT}/${repo}" </dev/null; then
    echo "warning: could not clone ${repo}" >&2
    failed=1
  fi
done <"${LIST}"
exit "$failed"
