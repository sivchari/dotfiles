#!/bin/bash
set -euo pipefail

# Go source build
GO_DIR="${HOME}/workspace/go/go"
GO_PROFILE_BIN="/etc/profiles/per-user/$(id -un)/bin/go"
GOOS_VALUE="$("${GO_PROFILE_BIN}" env GOOS)"
GOARCH_VALUE="$("${GO_PROFILE_BIN}" env GOARCH)"
# bootstrap.bash writes ../go-<goos>-<goarch>-bootstrap; sync.zsh globs for it.
GO_BOOTSTRAP_DIR="${HOME}/workspace/go/go-${GOOS_VALUE}-${GOARCH_VALUE}-bootstrap"

if [ ! -d "${GO_DIR}" ]; then
  mkdir -p "${HOME}/workspace/go"
  git clone https://go.googlesource.com/go "${GO_DIR}"
fi

if [ ! -d "${GO_BOOTSTRAP_DIR}" ]; then
  cd "${GO_DIR}/src"
  GOROOT_BOOTSTRAP="$("${GO_PROFILE_BIN}" env GOROOT)" GOOS="${GOOS_VALUE}" GOARCH="${GOARCH_VALUE}" ./bootstrap.bash
fi

if [ ! -x "${GO_DIR}/bin/go" ]; then
  cd "${GO_DIR}/src"
  GOROOT_BOOTSTRAP="${GO_BOOTSTRAP_DIR}" ./make.bash
fi

# gokui sets up Claude Code and Codex; its Claude plugin starts gopls-lazy.
# GOBIN matches configs/sheldon/zsh/sync.zsh. Tools already there are kept.
export GOBIN="${GO_DIR}/bin"
# gokui is private: skip the module proxy and fetch it over SSH (git.nix rewrites
# https to ssh).
export GOPRIVATE="github.com/sivchari/gokui"
for tool in gokui gopls-lazy; do
  if [ ! -x "${GOBIN}/${tool}" ]; then
    "${GO_DIR}/bin/go" install "github.com/sivchari/${tool}/cmd/${tool}@latest"
  fi
done

# Both Claude Code profiles; the second is the claude-personal alias.
CLAUDE_CONFIG_DIR="${HOME}/.claude" "${GOBIN}/gokui" install
CLAUDE_CONFIG_DIR="${HOME}/.claude-personal" "${GOBIN}/gokui" install --only claude
