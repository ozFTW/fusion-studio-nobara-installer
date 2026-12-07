#!/bin/bash

# link-fusion.sh — Point a stable symlink (e.g. Fusion21) at a versioned install
#
# Usage: ./link-fusion.sh <versioned_install_dir> <link_path>
# Example: ./link-fusion.sh /opt/BlackmagicDesign/Fusion21.2.1 /opt/BlackmagicDesign/Fusion21

set -e

TARGET="$1"
LINK="$2"

if [ -z "$TARGET" ] || [ -z "$LINK" ]; then
  echo "Usage: $0 <versioned_install_dir> <link_path>"
  exit 1
fi

if [ ! -d "$TARGET" ]; then
  echo "❌ Not a directory: $TARGET"
  exit 1
fi

# A real (non-symlink) directory at the link path is an older unversioned
# install. Move it aside rather than deleting it.
if [ -e "$LINK" ] && [ ! -L "$LINK" ]; then
  BACKUP="${LINK}_previous"
  echo "⚠️  $LINK is a real folder (an older unversioned install)."
  if [ -e "$BACKUP" ]; then
    echo "❌ $BACKUP already exists; move or remove it first."
    exit 1
  fi
  read -p "Move it to $BACKUP so it can become a link? [y/N]: " confirm
  if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "❌ Link not created."
    exit 1
  fi
  sudo mv "$LINK" "$BACKUP"
fi

sudo ln -sfn "$TARGET" "$LINK"
echo "🔗 $LINK -> $TARGET"
