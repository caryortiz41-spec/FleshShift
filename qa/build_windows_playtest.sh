#!/usr/bin/env bash
# Linux-hosted Windows x86_64 playtest packaging using official Godot runtime.
set -euo pipefail
project="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="${1:-$HOME/FLESHSHIFT-windows-playtest}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
cache="$HOME/.cache/fleshshift/windows-runtime"
archive="$cache/Godot_v4.7.2-stable_win64.exe.zip"
url="https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip"
mkdir -p "$cache"
if [[ ! -s "$archive" ]]; then
  echo "Downloading official Godot 4.7.2 Windows x64 runtime..."
  curl -fL --retry 3 --connect-timeout 20 --max-time 250 -o "$archive.part" "$url"
  mv "$archive.part" "$archive"
fi
unzip -tq "$archive" > /dev/null
zip_source="Godot_v4.7.2-stable_win64.exe"
unzip -Z1 "$archive" | grep -qx "$zip_source" || { echo "Official Windows executable missing" >&2; exit 1; }

tmp="$(mktemp -d)"
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT
(cd "$project" && timeout 75 godot4 --headless --path . --editor --quit >"$tmp/import.log" 2>&1)
(cd "$project" && timeout 120 godot4 --headless --path . --export-pack 'Windows Playtest' "$tmp/FLESHSHIFT.pck" >"$tmp/export.log" 2>&1) || { tail -35 "$tmp/export.log" >&2; exit 1; }
[[ -s "$tmp/FLESHSHIFT.pck" ]] || { echo "Missing Windows game data" >&2; exit 1; }
unzip -p "$archive" "$zip_source" > "$tmp/FLESHSHIFT.exe"
[[ $(head -c 2 "$tmp/FLESHSHIFT.exe") == MZ ]] || { echo 'Windows executable has invalid PE signature' >&2; exit 1; }
file "$tmp/FLESHSHIFT.exe" | grep -q 'PE32+' || { echo 'Windows 64-bit executable verification failed' >&2; exit 1; }
# A Linux runtime can check that the cross-platform PCK initializes. This is
# NOT a substitute for the friend's Windows runtime and gameplay testing.
(cd "$tmp" && XDG_DATA_HOME="$tmp/godot_userdata" timeout 45 godot4 --headless --main-pack "$tmp/FLESHSHIFT.pck" --quit-after 18 >"$tmp/smoke.log" 2>&1) || { tail -35 "$tmp/smoke.log" >&2; exit 1; }
if grep -Eq 'SCRIPT ERROR|Parse Error|ERROR:|Failed loading' "$tmp/smoke.log"; then
  tail -35 "$tmp/smoke.log" >&2; exit 1
fi

cat > "$tmp/Play-FLESHSHIFT.bat" <<'BATCH'
@echo off
cd /d "%~dp0"
"%~dp0FLESHSHIFT.exe" --main-pack "%~dp0FLESHSHIFT.pck" %*
BATCH
cat > "$tmp/README-WINDOWS.txt" <<'README'
FLESHSHIFT — Windows 10/11 x64 Development Playtest
=====================================================
1. Right-click the ZIP file and select Extract All.
2. Open the extracted folder (do NOT launch from inside the ZIP).
3. Double-click Play-FLESHSHIFT.bat to start the game.
   If the batch file is blocked, you can also double-click FLESHSHIFT.exe;
   keep FLESHSHIFT.pck alongside it with the same base filename.
4. No Godot installation or administrator privileges should be needed.

AFTER PLAYING: Double-click FLESHSHIFT-Feedback-Form.html in your browser.
Answer what you liked, disliked, found frustrating, and any bugs.
Click "Email report to Cary" to open an email draft addressed to
cary.ortiz@proton.me. Review it and press Send in your email application.
No automatic sending occurs. If email drafting does not work, choose
"Copy report" or "Save report as .txt" and email it manually.
The form works offline and doesn't upload results to a website.

This is an UNSIGNED early test build. Windows SmartScreen may show a warning
because it is not signed by a trusted software publisher. Only run software
you trust. Your friend should not disable Windows security globally.

Controls: A/D or arrows = move, Space = jump, J = attack, K = switch form,
L = super, Shift = dodge, Escape = pause/controls. Check in-game help.

Please tell the developer:
- Windows version, CPU/GPU and approximate frame rate (if known)
- Whether title, World I and full-screen/windowed graphics render correctly
- Any crashes, missing assets, audio or controller/keyboard issues
- The world/checkpoint, form and steps to reproduce any gameplay issue
- Whether save and Continue work after exiting and reopening

Windows saves are stored under the user's Windows AppData Godot directory,
not included in this ZIP. No playtest save files are distributed.

This is a test build, not a finished game. Windows functionality must be
confirmed by a person running it on Windows; it was cross-compiled and
package-checked on a Linux computer.
README
cp "$project/qa/tester_feedback.html" "$tmp/FLESHSHIFT-Feedback-Form.html"
curl -fLs --retry 2 --max-time 25 'https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/LICENSE.txt' -o "$tmp/GODOT-LICENSE.txt"
(cd "$tmp" && sha256sum FLESHSHIFT.exe FLESHSHIFT.pck > SHA256SUMS.txt)
# Move the finished constituent files and publish a zip without save data.
for name in FLESHSHIFT.exe FLESHSHIFT.pck Play-FLESHSHIFT.bat FLESHSHIFT-Feedback-Form.html README-WINDOWS.txt GODOT-LICENSE.txt SHA256SUMS.txt; do
  cp -f "$tmp/$name" "$out/$name"
done
(cd "$out" && zip -q -9 -T "FLESHSHIFT-Windows-x64-playtest.zip" FLESHSHIFT.exe FLESHSHIFT.pck Play-FLESHSHIFT.bat FLESHSHIFT-Feedback-Form.html README-WINDOWS.txt GODOT-LICENSE.txt SHA256SUMS.txt)
(cd "$out" && sha256sum -c SHA256SUMS.txt)
printf 'WINDOWS PLAYTEST PACKAGE BUILT: %s\n' "$out/FLESHSHIFT-Windows-x64-playtest.zip"
ls -lh "$out/FLESHSHIFT-Windows-x64-playtest.zip" "$out/FLESHSHIFT.exe" "$out/FLESHSHIFT.pck"
