
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================
# WebTerminal Installer
# GitHub: https://github.com/lurma813/WebTerminal
# ==========================================

RELEASE_BASE="https://github.com/lurma813/WebTerminal/releases/latest/download"
INSTALL_DIR="/usr/local/bin"
INSTALL_NAME="WebTerminal"

log() {
    printf '[WebTerminal] %s\n' "$*"
}

die() {
    printf '[WebTerminal] ERROR: %s\n' "$*" >&2
    exit 1
}

# Check root permission
if [[ "$EUID" -ne 0 ]]; then
    die "Please run this installer with sudo."
fi

# Check dependencies
for cmd in curl tar find install uname mktemp; do
    command -v "$cmd" >/dev/null 2>&1 ||
        die "Required command not found: $cmd"
done

# Detect architecture
ARCH="$(uname -m)"

case "$ARCH" in
    x86_64|amd64)
        ASSET="WebTerminal-linux-x64.tgz"
        ;;
    aarch64|arm64|armv7l|armv7|armv6l|armv6|armv8l)
        ASSET="WebTerminal-linux-arm.tgz"
        ;;
    *)
        die "Unsupported architecture: $ARCH"
        ;;
esac

# Prepare temporary directory
TMP_DIR="$(mktemp -d)"

cleanup() {
    rm -rf "$TMP_DIR"
}

trap cleanup EXIT

ARCHIVE="$TMP_DIR/$ASSET"
DOWNLOAD_URL="$RELEASE_BASE/$ASSET"

# Download
log "WebTerminal Installer"
log "Detected architecture: $ARCH"
log "Selected package: $ASSET"
log "Downloading latest release..."

curl \
    --fail \
    --location \
    --silent \
    --show-error \
    --retry 3 \
    --connect-timeout 20 \
    "$DOWNLOAD_URL" \
    --output "$ARCHIVE" ||
    die "Download failed. Please check your internet connection and release assets."

# Extract
log "Extracting package..."

tar -xzf "$ARCHIVE" -C "$TMP_DIR" ||
    die "Failed to extract archive."

# Find executable
BINARY_PATH="$(
    find "$TMP_DIR" -type f -name "$INSTALL_NAME" -print -quit
)"

if [[ -z "$BINARY_PATH" ]]; then
    die "WebTerminal executable not found in archive."
fi

# Install
log "Installing WebTerminal..."

mkdir -p "$INSTALL_DIR"

install -m 0755 \
    "$BINARY_PATH" \
    "$INSTALL_DIR/$INSTALL_NAME"

# Verify installation
if [[ ! -x "$INSTALL_DIR/$INSTALL_NAME" ]]; then
    die "Installation verification failed."
fi

# Success
log "Installation completed successfully!"

echo ""
echo "=========================================="
echo " WebTerminal installed successfully!"
echo "=========================================="
echo ""
echo " Installation : $INSTALL_DIR/$INSTALL_NAME"
echo " Architecture : $ARCH"
echo " Package      : $ASSET"
echo ""
echo " Start WebTerminal:"
echo ""
echo "   WebTerminal --login admin:YOUR_PASSWORD"
echo ""
echo " Open in browser:"
echo ""
echo "   http://127.0.0.1:7681"
echo ""
echo " Security:"
echo " - Use a strong password."
echo " - Do not run WebTerminal as root."
echo " - Only expose it publicly with authentication."
echo ""
echo "=========================================="
