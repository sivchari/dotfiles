#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOCAL_NIX_PATH="${DOTFILES_LOCAL_NIX:-$HOME/.config/dotfiles/local.nix}"

if [ ! -f "${LOCAL_NIX_PATH}" ]; then
  echo "error: ${LOCAL_NIX_PATH} not found. Run bootstrap.sh first or set DOTFILES_LOCAL_NIX." >&2
  exit 1
fi

case "$(uname -s)" in
Darwin)
  DOTFILES_LOCAL_NIX="${LOCAL_NIX_PATH}" \
    sudo --preserve-env=DOTFILES_LOCAL_NIX darwin-rebuild switch --impure --flake "${REPO_DIR}#mac"
  ;;
*)
  echo "error: $(uname -s) is not supported yet." >&2
  exit 1
  ;;
esac
