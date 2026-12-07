#!/bin/bash

# select-fusion.sh — Choose which installed Fusion version the stable link uses
#
# Scans /opt/BlackmagicDesign for versioned installs (Fusion21.2.1,
# FusionRenderNode21.1, ...) and points the matching stable link
# (Fusion21, FusionRenderNode21) at the one you pick.
#
# Usage: ./select-fusion.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE="/opt/BlackmagicDesign"

# Versioned dirs look like Fusion21.2.1 / FusionRenderNode21.1 (a dot after the
# major number); the bare Fusion21 entries are the links.
mapfile -t VERSIONS < <(find "$BASE" -maxdepth 1 -type d -regex '.*/Fusion\(RenderNode\)?[0-9]+\(\.[0-9]+\)+' 2>/dev/null | sort -V)

if [ "${#VERSIONS[@]}" -eq 0 ]; then
  echo "❌ No versioned Fusion installs found in $BASE."
  echo "   Run ./install.sh first."
  exit 1
fi

echo "Installed Fusion versions:"
i=1
for dir in "${VERSIONS[@]}"; do
  name="$(basename "$dir")"
  major="$(echo "$name" | sed -E 's/^(Fusion(RenderNode)?[0-9]+).*/\1/')"
  current=""
  if [ -L "$BASE/$major" ] && [ "$(readlink -f "$BASE/$major")" = "$(readlink -f "$dir")" ]; then
    current="  ← active ($major)"
  fi
  printf "  %d) %s%s\n" "$i" "$name" "$current"
  i=$((i + 1))
done
echo ""

read -p "Select a version to link [1-${#VERSIONS[@]}, blank to cancel]: " choice
[ -z "$choice" ] && exit 0
if ! [[ "$choice" =~ ^[0-9]+$ ]] || [ "$choice" -lt 1 ] || [ "$choice" -gt "${#VERSIONS[@]}" ]; then
  echo "❌ Invalid choice."
  exit 1
fi

TARGET="${VERSIONS[$((choice - 1))]}"
MAJOR="$(basename "$TARGET" | sed -E 's/^(Fusion(RenderNode)?[0-9]+).*/\1/')"
"$SCRIPT_DIR/scripts/link-fusion.sh" "$TARGET" "$BASE/$MAJOR"
