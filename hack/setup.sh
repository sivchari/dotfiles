#!/bin/bash
set -euo pipefail

AGENT_KIT_DIR="${HOME}/workspace/sivchari/agent-kit"

if [ ! -d "${AGENT_KIT_DIR}" ]; then
  mkdir -p "$(dirname "${AGENT_KIT_DIR}")"
  git clone https://github.com/sivchari/agent-kit "${AGENT_KIT_DIR}"
fi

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
