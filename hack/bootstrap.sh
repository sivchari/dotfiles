#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
USERNAME="$(id -un)"
# Only used to label the SSH key on GitHub; never written into the flake.
HOSTNAME_VALUE="$(scutil --get LocalHostName 2>/dev/null || hostname -s)"
LOCAL_NIX_DIR="${HOME}/.config/dotfiles"
LOCAL_NIX_PATH="${LOCAL_NIX_DIR}/local.nix"

# Install Nix if not present
if ! command -v nix &>/dev/null; then
  sh <(curl -fsSL https://nixos.org/nix/install)
  # shellcheck disable=SC1091
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

# The login name is the only per-machine value; keep it out of the repo.
mkdir -p "${LOCAL_NIX_DIR}"
cat >"$LOCAL_NIX_PATH" <<EOF
{
  username = "${USERNAME}";
}
EOF

# Apply configuration once so gh and other managed tools are available.
DOTFILES_LOCAL_NIX="${LOCAL_NIX_PATH}" sudo --preserve-env=DOTFILES_LOCAL_NIX nix \
  --extra-experimental-features nix-command \
  --extra-experimental-features flakes \
  run nix-darwin -- switch --impure --flake "${REPO_DIR}#mac"

# SSH key for GitHub: home/ssh.nix authenticates and home/git.nix signs
# commits with ~/.ssh/id_rsa, so create that key if it is missing.
SSH_KEY="${HOME}/.ssh/id_rsa"
SSH_PUB_KEY="${SSH_KEY}.pub"

if [ ! -f "$SSH_KEY" ]; then
  mkdir -p "${HOME}/.ssh"
  chmod 700 "${HOME}/.ssh"
  ssh-keygen -t rsa -b 4096 -f "$SSH_KEY" -C "${USERNAME}@${HOSTNAME_VALUE}"
fi

if [ ! -f "$SSH_PUB_KEY" ]; then
  ssh-keygen -y -f "$SSH_KEY" >"$SSH_PUB_KEY"
fi

# Register the key with GitHub for both authentication and commit signing.
if ! command -v gh &>/dev/null; then
  echo "gh not found; open a new shell and run 'make bootstrap' again to register ${SSH_PUB_KEY} on GitHub" >&2
else
  # Compare "<type> <key>" only: GitHub returns keys without the comment.
  PUBLIC_KEY="$(awk '{print $1, $2}' "$SSH_PUB_KEY")"

  has_github_ssh_key() {
    local key_type="$1"
    local endpoint

    case "$key_type" in
    authentication)
      endpoint="/user/keys"
      ;;
    signing)
      endpoint="/user/ssh_signing_keys"
      ;;
    *)
      return 1
      ;;
    esac

    gh api "${endpoint}" --paginate --jq '.[].key' 2>/dev/null | grep -Fqx "$PUBLIC_KEY"
  }

  if ! gh auth status -h github.com &>/dev/null; then
    gh auth login -p ssh
  fi

  # A login made earlier may lack the scopes for adding keys.
  scopes="$(gh api -i /user 2>/dev/null | awk 'tolower($1) == "x-oauth-scopes:" {print}')"
  if [[ "$scopes" != *"admin:public_key"* || "$scopes" != *"admin:ssh_signing_key"* ]]; then
    gh auth refresh -h github.com -s admin:ssh_signing_key,admin:public_key
  fi

  if ! has_github_ssh_key signing; then
    gh ssh-key add "$SSH_PUB_KEY" --title "${HOSTNAME_VALUE}" --type signing
  fi

  if ! has_github_ssh_key authentication; then
    gh ssh-key add "$SSH_PUB_KEY" --title "${HOSTNAME_VALUE}" --type authentication
  fi
fi
