#!/bin/bash
# Installs (or updates) Glog on a Mac. Run it in Terminal:
#   curl -fsSL https://raw.githubusercontent.com/alffiras/Glog-updates/main/mac/install.sh | bash
# It reads mac/latest.json from the updates repository, downloads the zip for this Mac in parts,
# checks it against the SHA-256 there, and puts Glog.app in /Applications (or ~/Applications).
set -euo pipefail

BASE="${GLOG_BASE:-https://raw.githubusercontent.com/alffiras/Glog-updates/${GLOG_BRANCH:-main}/mac}"
say() { printf '\033[1m%s\033[0m\n' "$*"; }
fail() { printf '\033[31m%s\033[0m\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || fail "This installer is for macOS."
# Apple silicon, even from a Terminal running under Rosetta
if [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = "1" ]; then ARCH=arm64; else ARCH=x64; fi

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
curl -fsSL "$BASE/latest.json" -o "$TMP/latest.json" || fail "Couldn't reach the Glog updates repository."
get() { plutil -extract "$1" raw -o - "$TMP/latest.json" 2>/dev/null; }
VERSION="$(get version)" || fail "The update list looks broken."
SUM="$(get "builds.$ARCH.sha256")" || fail "There is no Glog build for this Mac ($ARCH) yet."
say "Getting Glog $VERSION for $([ "$ARCH" = arm64 ] && echo 'Apple silicon' || echo 'Intel')..."

: > "$TMP/Glog.zip"
i=0
while PART="$(get "builds.$ARCH.parts.$i")"; do
  curl -fL --progress-bar "$BASE/$VERSION/$ARCH/$PART" >> "$TMP/Glog.zip" || fail "Download failed. Try again."
  i=$((i + 1))
done
[ "$i" -gt 0 ] || fail "The update list has no files for this Mac."
[ "$(shasum -a 256 "$TMP/Glog.zip" | cut -d' ' -f1)" = "$SUM" ] || fail "The download didn't match its checksum. Try again."

DEST=/Applications
[ -w "$DEST" ] || { DEST="$HOME/Applications"; mkdir -p "$DEST"; }
if pgrep -x Glog >/dev/null 2>&1; then say "Closing the running Glog..."; osascript -e 'quit app "Glog"' >/dev/null 2>&1 || true; sleep 2; pkill -x Glog 2>/dev/null || true; fi
rm -rf "$DEST/Glog.app"
ditto -x -k "$TMP/Glog.zip" "$DEST"            # ditto keeps the framework's symlinks
xattr -dr com.apple.quarantine "$DEST/Glog.app" 2>/dev/null || true

say "Glog $VERSION is in $DEST. Starting him..."
open "$DEST/Glog.app"
cat <<'EOF'

He shows up on your desktop, and his icon is in the menu bar (top right).
 - Click the menu bar icon > Settings... > API Keys to add your Claude and OpenAI keys.
 - macOS will ask for the microphone the first time: allow it.
 - For him to see your screen: System Settings > Privacy & Security > Screen & System Audio Recording > turn on Glog, then quit and reopen him.
To update later, run the same command again.
EOF
