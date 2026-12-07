#!/bin/sh
set -eu

REPO="light-cms/md2smd"
VERSION="${MD2SMD_VERSION:-latest}"

OS="$(uname -s)"
ARCH="$(uname -m)"

case "$OS" in
  Linux)  OS="Linux" ;;
  Darwin) OS="Darwin" ;;
  *) echo "Unsupported OS: $OS" >&2; exit 1 ;;
esac

case "$ARCH" in
  x86_64|amd64) ARCH="x86_64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  i386|i686)     ARCH="i386" ;;
  *) echo "Unsupported architecture: $ARCH" >&2; exit 1 ;;
esac

ASSET="md2smd_${OS}_${ARCH}.tar.gz"

if [ "$VERSION" = "latest" ]; then
  URL="https://github.com/${REPO}/releases/latest/download/${ASSET}"
else
  case "$VERSION" in
    v*) ;;
    *) VERSION="v${VERSION}" ;;
  esac
  URL="https://github.com/${REPO}/releases/download/${VERSION}/${ASSET}"
fi

INSTALL_DIR="${INSTALL_DIR:-/usr/bin}"
mkdir -p "$INSTALL_DIR"

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT INT TERM

echo "Downloading md2smd (${OS}/${ARCH}) ${VERSION}..."
echo "  -> ${URL}"

if ! curl -fL "$URL" -o "$TMPDIR/${ASSET}"; then
  echo "Failed to download ${URL}" >&2
  echo "Check https://github.com/${REPO}/releases for available assets." >&2
  exit 1
fi

tar -xzf "$TMPDIR/${ASSET}" -C "$TMPDIR"

if [ ! -f "$TMPDIR/md2smd" ]; then
  echo "Binary not found inside archive" >&2
  exit 1
fi

cp "$TMPDIR/md2smd" "$INSTALL_DIR/md2smd"
chmod +x "$INSTALL_DIR/md2smd"

echo "Installed md2smd to $INSTALL_DIR/md2smd"
echo "Run: $INSTALL_DIR/md2smd --help"

if ! echo "$PATH" | tr ':' '\n' | grep -qx "$INSTALL_DIR"; then
  echo "Note: $INSTALL_DIR is not in your PATH. Add it with:"
fi

