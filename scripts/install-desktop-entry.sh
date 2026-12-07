#!/bin/bash

# install-desktop-entry.sh — Installs an application-menu launcher for Fusion
#
# Usage: ./install-desktop-entry.sh <install_dir> <name> <comment> <icon_path> <desktop_filename>

set -e

INSTALL_DIR="$1"
NAME="$2"
COMMENT="$3"
ICON="$4"
DESKTOP_FILENAME="${5:-fusion21.desktop}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE="$SCRIPT_DIR/desktop-entry.template"
RUN_FUSION="$SCRIPT_DIR/run-fusion.sh"
TARGET_DIR="$HOME/.local/share/applications"

if [ -z "$INSTALL_DIR" ] || [ -z "$NAME" ]; then
  echo "Usage: $0 <install_dir> <name> <comment> <icon_path> [desktop_filename]"
  exit 1
fi

echo "📦 Installing $DESKTOP_FILENAME to your application menu..."

if [ ! -f "$TEMPLATE" ]; then
  echo "❌ Could not find $TEMPLATE."
  exit 1
fi

if [ ! -f "$RUN_FUSION" ]; then
  echo "❌ Could not find run-fusion.sh next to this script."
  exit 1
fi

chmod +x "$RUN_FUSION"
mkdir -p "$TARGET_DIR"

# Desktop Exec fields quote paths with double quotes; run-fusion.sh takes the
# install dir as its argument so one launcher script serves every product.
EXEC="\"$RUN_FUSION\" \"$INSTALL_DIR\""

sed \
  -e "s|__NAME__|$NAME|" \
  -e "s|__COMMENT__|$COMMENT|" \
  -e "s|__ICON__|$ICON|" \
  -e "s|__RUN_FUSION_SH__|$EXEC|" \
  "$TEMPLATE" > "$TARGET_DIR/$DESKTOP_FILENAME"
chmod +x "$TARGET_DIR/$DESKTOP_FILENAME"

echo "🔄 Refreshing KDE launcher database..."
kbuildsycoca6 > /dev/null 2>&1 || update-desktop-database "$TARGET_DIR" > /dev/null 2>&1 || true

echo "✅ Done! Search for '$NAME' in your application launcher."
