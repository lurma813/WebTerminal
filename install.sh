#!/bin/sh
set -eu

REPO_BASE="https://github.com/lurma813/WebTerminal/releases/latest/download"
INSTALL_DIR="${INSTALL_DIR:-${HOME}/.local/bin}"

say() { printf '%s\n' "$*"; }
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }

command -v tar >/dev/null 2>&1 || fail "tar is required."

ARCH="$(uname -m)"
case "$ARCH" in
    x86_64|amd64) ASSET="WebTerminal-linux-x64.tgz" ;;
    aarch64|arm64|armv7l|armv7|armv6l|armv6|armv8l)
        ASSET="WebTerminal-linux-arm.tgz" ;;
    *) fail "Unsupported Linux architecture: ${ARCH}. Supported: x86_64 and ARM." ;;
esac

if command -v curl >/dev/null 2>&1; then
    DOWNLOADER="curl"
elif command -v wget >/dev/null 2>&1; then
    DOWNLOADER="wget"
else
    fail "curl or wget is required."
fi

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT HUP INT TERM

ARCHIVE="${TMP_DIR}/${ASSET}"
URL="${REPO_BASE}/${ASSET}"

say "WebTerminal installer"
say "Detected architecture: ${ARCH}"
say "Downloading ${ASSET}..."

if [ "$DOWNLOADER" = "curl" ]; then
    curl -fL --retry 3 --connect-timeout 15 "$URL" -o "$ARCHIVE"
else
    wget -O "$ARCHIVE" "$URL"
fi

tar -xzf "$ARCHIVE" -C "$TMP_DIR" ||
    fail "Unable to extract the release archive."

BINARY="$(find "$TMP_DIR" -type f -name WebTerminal -print -quit)"
[ -n "$BINARY" ] || fail "No WebTerminal executable found in the archive."

mkdir -p "$INSTALL_DIR"
install -m 755 "$BINARY" "${INSTALL_DIR}/WebTerminal"

say ""
say "Installed successfully: ${INSTALL_DIR}/WebTerminal"
if [ "$INSTALL_DIR" = "${HOME}/.local/bin" ]; then
    case ":${PATH}:" in
        *":${INSTALL_DIR}:"*) ;;
        *)
            say "Add ~/.local/bin to PATH if it is not already there:"
            say '  echo '\''export PATH="$HOME/.local/bin:$PATH"'\'' >> ~/.profile'
            say '  . ~/.profile'
            ;;
    esac
fi
say ""
say "Start with:"
say "  ${INSTALL_DIR}/WebTerminal --login admin:change-me"
say "Then open http://127.0.0.1:7681"
say "Replace 'change-me' with a strong password."
