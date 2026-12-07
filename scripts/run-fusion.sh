#!/bin/bash

# run-fusion.sh — Launch a Blackmagic Fusion install with the local zlib shim
#
# Usage: ./run-fusion.sh [install_dir]
# Defaults to /opt/BlackmagicDesign/Fusion21 if no dir is given.

INSTALL_DIR="${1:-/opt/BlackmagicDesign/Fusion21}"

export LD_LIBRARY_PATH=~/fusion-runtime/lib64:$LD_LIBRARY_PATH

# Fusion Studio ships the GUI "Fusion" binary; Fusion Render Node ships the
# headless "FusionServer" binary. Prefer the GUI binary when both are present.
if [ -x "$INSTALL_DIR/Fusion" ]; then
  BINARY="$INSTALL_DIR/Fusion"
elif [ -x "$INSTALL_DIR/FusionServer" ]; then
  BINARY="$INSTALL_DIR/FusionServer"
else
  echo "❌ No Fusion binary found in $INSTALL_DIR"
  echo "➡️ Make sure it's installed and try again."
  exit 1
fi

echo "🚀 Launching $(basename "$BINARY") from $INSTALL_DIR..."
"$BINARY"
