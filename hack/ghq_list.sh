#!/bin/bash
# Save "<path under the ghq root><TAB><origin URL>" for hack/ghq_restore.sh.
# Directories here are not named after the host and owner, so the path alone
# is not enough to clone again. The list lives outside this public repo because
# it names private repositories.
set -euo pipefail

LIST="${HOME}/.config/dotfiles/ghq_list.txt"
ROOT="$(ghq root)"

mkdir -p "$(dirname "${LIST}")"
# Write to a temporary file first so a failure keeps the old list.
repos="$(ghq list)"
while IFS= read -r repo; do
  # Linked worktrees have a .git file; only their main checkout is saved.
  [ -d "${ROOT}/${repo}/.git" ] || continue
  url="$(git -C "${ROOT}/${repo}" config --get remote.origin.url || true)"
  if [ -z "$url" ]; then
    echo "warning: ${repo} has no origin, not saved" >&2
    continue
  fi
  # Drop credentials embedded in https URLs.
  url="$(sed -E 's#^(https?://)[^/@]*@#\1#' <<<"$url")"
  printf '%s\t%s\n' "$repo" "$url"
done <<<"$repos" >"${LIST}.tmp"
mv "${LIST}.tmp" "${LIST}"
echo "Saved $(wc -l <"${LIST}" | tr -d ' ') repositories to ${LIST}"
