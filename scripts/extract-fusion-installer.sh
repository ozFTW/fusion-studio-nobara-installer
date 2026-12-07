#!/bin/bash

# extract-fusion-installer.sh — Extracts Fusion Studio .run installer manually
# Adapted for Fusion Studio 21.0.3 -> /opt/BlackmagicDesign/Fusion21

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$PROJECT_DIR"

INSTALLER="$1"
INSTALL_DIR="${2:-/opt/BlackmagicDesign/Fusion21}"

if [ -z "$INSTALLER" ]; then
  echo "❌ Please provide the path to the .run installer."
  echo "Usage: ./extract-fusion-installer.sh Blackmagic_Fusion_Studio_Linux_21.0.3_installer.run"
  exit 1
fi

if [ ! -f "$INSTALLER" ]; then
  echo "❌ File not found: $INSTALLER"
  exit 1
fi

# The Blackmagic .run is a self-extracting archive with a gzip-compressed
# SquashFS image embedded at a byte offset. Rather than dumping the whole
# ~3.7 GB with binwalk, locate the SquashFS superblock ("hsqs") directly and
# unsquash straight from the installer.
echo "🔍 Locating SquashFS image inside: $INSTALLER"

OFFSET=""
while read -r off; do
  if unsquashfs -o "$off" -s "$INSTALLER" >/dev/null 2>&1; then
    OFFSET="$off"
    break
  fi
done < <(LC_ALL=C grep -aboP '\x68\x73\x71\x73' "$INSTALLER" | cut -d: -f1)

if [ -z "$OFFSET" ]; then
  echo "❌ Could not find a valid SquashFS image in the installer."
  exit 1
fi

echo "📦 Found SquashFS at offset $OFFSET — unpacking..."
rm -rf fusion-unpacked
unsquashfs -o "$OFFSET" -d fusion-unpacked "$INSTALLER"

echo "📁 Ready to install to $INSTALL_DIR/"

if [ -d "$INSTALL_DIR/" ]; then
  read -p "⚠️  Folder already exists. Overwrite existing Fusion install? [y/N]: " confirm
  if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "❌ Installation cancelled."
    exit 1
  fi
  echo "🧹 Removing old install..."
  sudo rm -rf "$INSTALL_DIR/"
fi

echo "📁 Copying files (this may take a moment)..."
sudo mkdir -p "$INSTALL_DIR/"
sudo cp -r fusion-unpacked/* "$INSTALL_DIR/"

# The SquashFS image carries several root-only (drwx------) directories, e.g.
# Frameworks/. Left as-is, Fusion (running as your user) can't read its own
# bundled libraries via RPATH ($ORIGIN/Frameworks/lib) and fails to launch.
# Make the whole install world-readable/searchable, like the official installer.
echo "🔓 Fixing permissions (making install readable by all users)..."
sudo chmod -R a+rX "$INSTALL_DIR/"

echo "✅ Fusion Studio extracted to $INSTALL_DIR/"

echo ""
echo "🌀 It is recommended to log out or reboot your system before launching Fusion the first time."
echo "This helps KDE properly refresh environment variables and desktop entries."
echo ""
