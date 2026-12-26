#!/bin/sh
set -eu

REPO="MootComb/console"
BIN_NAME="kgx"

ARCH=$(uname -m)
case "${ARCH}" in
  x86_64|amd64) ASSET_ARCH="x86_64" ;;
  aarch64|arm64) ASSET_ARCH="arm64" ;;
  *) echo "Unsupported architecture: ${ARCH}" >&2; exit 1 ;;
esac

TAG=$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -n1)
if [ -z "${TAG}" ]; then
  echo "Failed to resolve latest release tag" >&2
  exit 1
fi

ASSET="artifacts-${ASSET_ARCH}-${TAG}.tar.gz"
URL="https://github.com/${REPO}/releases/download/${TAG}/${ASSET}"

WORKDIR="/tmp/kgx-install"
rm -rf "${WORKDIR}"
mkdir -p "${WORKDIR}"

echo "Downloading ${ASSET} (${TAG})..."
curl -fsSL "${URL}" -o "${WORKDIR}/${ASSET}"
tar -C "${WORKDIR}" -xzf "${WORKDIR}/${ASSET}"

chattr -i /usr/bin/${BIN_NAME} 2>/dev/null || true
rm -f /usr/bin/${BIN_NAME}
cp -v "${WORKDIR}/usr/local/bin/${BIN_NAME}" /usr/bin/${BIN_NAME}
chattr +i /usr/bin/${BIN_NAME}
rm -rf "${WORKDIR}"

echo "Installed ${BIN_NAME} ${TAG} (${ASSET_ARCH})"
