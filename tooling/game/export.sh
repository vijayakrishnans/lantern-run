#!/usr/bin/env bash
# Export Lantern Run for Windows, Linux and macOS with the local Godot, then zip
# each build as dist/game/<version>/lantern-run-<version>-<os>.zip.
#
#   tooling/game/export.sh            # GODOT defaults to ~/sdk/godot/Godot_v4.7.2-stable_linux.x86_64
#
# Exits non-zero if any export fails or the Linux build's --smoke check fails,
# so a broken game never reaches a pull request.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GAME="$ROOT/game"
GODOT="${GODOT:-$HOME/sdk/godot/Godot_v4.7.2-stable_linux.x86_64}"
WANT="4.7.2.stable"
VERSION="$(tr -d '[:space:]' < "$GAME/version.txt")"
OUT="$ROOT/dist/game"
REL="$OUT/$VERSION"

[ -x "$GODOT" ] || { echo "export: Godot not found at $GODOT (set GODOT=...)" >&2; exit 2; }
"$GODOT" --version | grep -q "^$WANT" || { echo "export: need Godot $WANT, got $("$GODOT" --version)" >&2; exit 2; }
[ -d "$HOME/.local/share/godot/export_templates/$WANT" ] || { echo "export: export templates $WANT are not installed" >&2; exit 2; }
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "export: game/version.txt must be x.y.z, got '$VERSION'" >&2; exit 2; }

# Keep the macOS bundle's version in step with version.txt.
sed -i -E "s/^(application\/(short_)?version)=\".*\"/\1=\"$VERSION\"/" "$GAME/export_presets.cfg"

rm -rf "$OUT/linux" "$OUT/windows" "$OUT/macos" "$REL"
mkdir -p "$OUT/linux" "$OUT/windows" "$OUT/macos" "$REL"

echo "export: importing assets"
"$GODOT" --headless --path "$GAME" --import >/dev/null 2>&1 || true

for preset in "Linux" "Windows Desktop" "macOS"; do
  case "$preset" in
    Linux) path="$OUT/linux/lantern-run.x86_64" ;;
    "Windows Desktop") path="$OUT/windows/lantern-run.exe" ;;
    macOS) path="$OUT/macos/lantern-run.zip" ;;
  esac
  echo "export: $preset"
  log="$OUT/export-${preset// /-}.log"
  if ! "$GODOT" --headless --path "$GAME" --export-release "$preset" "$path" >"$log" 2>&1 || [ ! -s "$path" ]; then
    tail -30 "$log" >&2; echo "export: $preset FAILED (log $log)" >&2; exit 1
  fi
done

echo "export: smoke-testing the Linux build"
"$OUT/linux/lantern-run.x86_64" --headless --audio-driver Dummy -- --smoke 2>&1 | tee "$OUT/smoke.log" | grep -q "^SMOKE OK v$VERSION" \
  || { cat "$OUT/smoke.log" >&2; echo "export: smoke FAILED" >&2; exit 1; }

credits() { cp "$GAME/assets/kenney/README.md" "$1/CREDITS-kenney.md"; printf 'Lantern Run %s\nArt, sound and fonts by Kenney (https://kenney.nl), CC0. Thank you, Kenney!\nMade with Godot Engine (https://godotengine.org).\n' "$VERSION" > "$1/README.txt"; }
credits "$OUT/linux"; credits "$OUT/windows"
(cd "$OUT/linux" && zip -qr9 "$REL/lantern-run-$VERSION-linux.zip" lantern-run.x86_64 README.txt CREDITS-kenney.md)
(cd "$OUT/windows" && zip -qr9 "$REL/lantern-run-$VERSION-windows.zip" lantern-run.exe README.txt CREDITS-kenney.md)
# Godot already zips the macOS .app bundle; add the same notes beside it.
cp "$OUT/macos/lantern-run.zip" "$REL/lantern-run-$VERSION-macos.zip"
credits "$OUT/macos"; (cd "$OUT/macos" && zip -q "$REL/lantern-run-$VERSION-macos.zip" README.txt CREDITS-kenney.md)

echo "export: done"
(cd "$REL" && ls -l --block-size=K *.zip | awk '{print "  " $5 "  " $9}')
