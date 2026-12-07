#!/bin/bash

# install.sh — One-shot installer for Blackmagic Fusion on Nobara / Fedora
#
# The only script you need to run directly. Everything else lives in scripts/.
#
# Usage: ./install.sh [path-to-installer.run]
#
# With no argument, it looks for any Blackmagic Fusion .run installer in this
# folder — Studio or Render Node, any version — and lets you pick if more
# than one is found.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS="$SCRIPT_DIR/scripts"
cd "$SCRIPT_DIR"

INSTALLER="$1"

if [ -z "$INSTALLER" ]; then
  mapfile -t CANDIDATES < <(ls Blackmagic_Fusion_*_Linux_*_installer.run 2>/dev/null)

  if [ "${#CANDIDATES[@]}" -eq 0 ]; then
    echo "❌ No Blackmagic Fusion .run installer found in $SCRIPT_DIR."
    echo "Usage: ./install.sh [path-to-installer.run]"
    exit 1
  elif [ "${#CANDIDATES[@]}" -eq 1 ]; then
    INSTALLER="${CANDIDATES[0]}"
  else
    echo "Multiple Fusion installers found:"
    select choice in "${CANDIDATES[@]}"; do
      if [ -n "$choice" ]; then
        INSTALLER="$choice"
        break
      fi
      echo "Invalid choice, try again."
    done
  fi
fi

if [ ! -f "$INSTALLER" ]; then
  echo "❌ File not found: $INSTALLER"
  exit 1
fi

# Detect product and version from the filename so the same script handles
# Studio and Render Node installers (and any future naming Blackmagic ships).
BASENAME="$(basename "$INSTALLER")"
if [[ "$BASENAME" =~ _([0-9]+(\.[0-9]+)*)(_installer\.run|_Linux\.zip)$ ]] || [[ "$BASENAME" =~ _([0-9]+(\.[0-9]+)*)_ ]]; then
  VERSION="${BASH_REMATCH[1]}"
else
  read -p "Could not detect a version in '$BASENAME'. Enter it (e.g. 21.2.1): " VERSION
  [ -z "$VERSION" ] && { echo "❌ Version required."; exit 1; }
fi
MAJOR="${VERSION%%.*}"

if [[ "$BASENAME" == *Render_Node* ]]; then
  PRODUCT="Fusion Render Node $MAJOR"
  DIR_PREFIX="FusionRenderNode"
  ICON_NAME="blackmagic-FusionRenderNode$MAJOR.png"
  DESKTOP_FILE="fusion-render-node-$MAJOR.desktop"
else
  PRODUCT="Fusion Studio $MAJOR"
  DIR_PREFIX="Fusion"
  ICON_NAME="blackmagic-Fusion$MAJOR.png"
  DESKTOP_FILE="fusion$MAJOR.desktop"
fi

BASE_DIR="/opt/BlackmagicDesign"
INSTALL_DIR="$BASE_DIR/$DIR_PREFIX$VERSION"   # e.g. /opt/BlackmagicDesign/Fusion21.2.1
LINK_DIR="$BASE_DIR/$DIR_PREFIX$MAJOR"        # e.g. /opt/BlackmagicDesign/Fusion21

echo "======================================================================"
echo " $PRODUCT ($VERSION) installer — using: $BASENAME"
echo " Install folder: $INSTALL_DIR"
echo "======================================================================"

echo ""
echo "▶ Step 1/3: Extracting installer to $INSTALL_DIR ..."
"$SCRIPTS/extract-fusion-installer.sh" "$INSTALLER" "$INSTALL_DIR"

echo ""
echo "▶ Step 2/3: Installing local zlib shim ..."
"$SCRIPTS/install-zlib-shim.sh"

echo ""
echo "▶ Step 3/3: Version link and application-menu launcher ..."
LINKED=0
CUR=""
[ -L "$LINK_DIR" ] && CUR=" (currently -> $(readlink "$LINK_DIR"))"
read -p "Link $LINK_DIR to $INSTALL_DIR?$CUR [Y/n]: " link_confirm
if [[ ! "$link_confirm" =~ ^[Nn]$ ]]; then
  "$SCRIPTS/link-fusion.sh" "$INSTALL_DIR" "$LINK_DIR" && LINKED=1
fi

# The launcher uses the stable link when it exists so ./select-fusion.sh can
# switch versions without touching the menu entry.
if [ "$LINKED" -eq 1 ] || [ -L "$LINK_DIR" ]; then
  LAUNCH_DIR="$LINK_DIR"
else
  LAUNCH_DIR="$INSTALL_DIR"
fi

"$SCRIPTS/install-desktop-entry.sh" \
  "$LAUNCH_DIR" \
  "$PRODUCT" \
  "Launch Blackmagic $PRODUCT" \
  "$LAUNCH_DIR/$ICON_NAME" \
  "$DESKTOP_FILE"

echo ""
echo "======================================================================"
echo " ✅ All done. Launch '$PRODUCT' from your app menu,"
echo "    or run:  ./scripts/run-fusion.sh \"$LAUNCH_DIR\""
echo "    Switch active version any time with:  ./select-fusion.sh"
echo ""
echo " 🌀 Tip: log out or reboot once before first launch so KDE picks up"
echo "    the new environment and desktop entry."
echo "======================================================================"
