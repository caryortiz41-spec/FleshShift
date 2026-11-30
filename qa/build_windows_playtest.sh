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

# The archive, feedback answers and build manifest all identify the exact source.
source_revision="$(git -C "$project" rev-parse --short=12 HEAD)"
source_date="$(date -u '+%Y-%m-%d %H:%M')"
source_state="clean"
if [[ -n "$(git -C "$project" status --porcelain --untracked-files=no)" ]]; then
  source_state="modified"
fi
build_id="${source_revision}-${source_state}"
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
setlocal
cd /d "%~dp0"
rem Store only the most recent run log beside this launcher; it is NOT
rem packaged or uploaded. This path must be writable (Extract All first).
"%~dp0FLESHSHIFT.exe" --main-pack "%~dp0FLESHSHIFT.pck" --log-file "%~dp0FLESHSHIFT-Last-Run.log" %*
set "GAME_EXIT=%ERRORLEVEL%"
if not "%GAME_EXIT%"=="0" (
  echo.
  echo FLESHSHIFT exited with code %GAME_EXIT%.
  echo See FLESHSHIFT-Last-Run.log and TROUBLESHOOTING-WINDOWS.txt.
  pause
)
exit /b %GAME_EXIT%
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

IF THE GAME CRASHES OR FAILS TO LAUNCH:
- Launch with Play-FLESHSHIFT.bat rather than directly with the EXE.
- The launcher creates FLESHSHIFT-Last-Run.log in the extracted folder.
- Open TROUBLESHOOTING-WINDOWS.txt for safe ways to report the problem.
- Review the log before sharing: logs may contain local folder/user names.
- Never include passwords, access tokens or unrelated private files.
- Only the last run is kept at this path; preserve a copy before relaunching
  if the problem is hard to reproduce. No log is sent automatically.
The Build ID is displayed on the form and automatically included in reports;
see BUILD-INFO.txt if you are asked which version you tested.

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
python3 - "$project/qa/tester_feedback.html" "$tmp/FLESHSHIFT-Feedback-Form.html" "$build_id" "$source_date" <<'PYHTML'
from pathlib import Path
import sys
source, destination, revision, date = sys.argv[1:]
content=Path(source).read_text(encoding='utf-8')
assert content.count('__FLESHSHIFT_BUILD_ID__') == 2
assert content.count('__FLESHSHIFT_BUILD_DATE__') == 2
assert all(ch.isalnum() or ch in '-_: .' for ch in revision + date)
Path(destination).write_text(content.replace('__FLESHSHIFT_BUILD_ID__', revision).replace('__FLESHSHIFT_BUILD_DATE__', date),encoding='utf-8')
PYHTML
cat > "$tmp/BUILD-INFO.txt" <<EOFINFO
FLESHSHIFT Windows playtest build
Build ID: $build_id
Git revision: $source_revision
Source tree at build: $source_state
Built (UTC): $source_date
Godot runtime: 4.7.2 stable Windows x64
Platform: Windows x86_64
Feedback recipient: cary.ortiz@proton.me

When reporting a problem, provide the Build ID above. The offline form
includes this ID automatically in every generated report.
EOFINFO
cat > "$tmp/TROUBLESHOOTING-WINDOWS.txt" <<'HELP'
FLESHSHIFT — Windows Playtest troubleshooting
============================================
The easiest way to help fix a bug is to send your observations, the build ID,
and (when useful) the relevant last-run log.

1. Extract the entire ZIP into a normal writable folder, such as Downloads.
2. Start with Play-FLESHSHIFT.bat (do not launch from inside the ZIP).
3. If a crash or unexpected failure occurs, check for the file
   FLESHSHIFT-Last-Run.log in the same extracted folder.
4. Open it in Notepad. It contains engine diagnostic output. It may include
   local paths, the Windows account name, hardware info, or other details.
   Read the log before sharing and remove anything private. Never send
   passwords, tokens, unrelated personal documents, or your save files.
5. Open FLESHSHIFT-Feedback-Form.html. Enter your Windows version, world,
   transformation, what you did, what happened, and what you expected.
   Include the relevant ERROR lines (with context) in the optional field.
6. Select Email report to Cary, then review and SEND the draft in your
   normal email app to cary.ortiz@proton.me. Alternatively save the report
   and attach a copy of the reviewed log to your email.

IMPORTANT:
- Nothing is uploaded automatically. The launcher writes a LOCAL log.
- The log is overwritten when the game is started again; make a copy if
  you need to preserve evidence of a hard-to-reproduce crash.
- FLESHSHIFT.exe can be started directly if the batch file is blocked, but
  that bypasses the explicit local log path from the batch launcher.
- This is an unsigned development build. Do not disable Windows Defender,
  antivirus, SmartScreen or Windows security globally.
- A hard crash may end before Godot can write useful error details. This
  log assists diagnostics but cannot guarantee a complete crash dump.
HELP
curl -fLs --retry 2 --max-time 25 'https://raw.githubusercontent.com/godotengine/godot/4.7.2-stable/LICENSE.txt' -o "$tmp/GODOT-LICENSE.txt"
(cd "$tmp" && sha256sum FLESHSHIFT.exe FLESHSHIFT.pck > SHA256SUMS.txt)
# Move the finished constituent files and publish a zip without save data.
for name in FLESHSHIFT.exe FLESHSHIFT.pck Play-FLESHSHIFT.bat FLESHSHIFT-Feedback-Form.html BUILD-INFO.txt README-WINDOWS.txt TROUBLESHOOTING-WINDOWS.txt GODOT-LICENSE.txt SHA256SUMS.txt; do
  cp -f "$tmp/$name" "$out/$name"
done
(cd "$out" && zip -q -9 -T "FLESHSHIFT-Windows-x64-playtest.zip" FLESHSHIFT.exe FLESHSHIFT.pck Play-FLESHSHIFT.bat FLESHSHIFT-Feedback-Form.html BUILD-INFO.txt README-WINDOWS.txt TROUBLESHOOTING-WINDOWS.txt GODOT-LICENSE.txt SHA256SUMS.txt)
(cd "$out" && sha256sum -c SHA256SUMS.txt)
printf 'WINDOWS PLAYTEST PACKAGE BUILT: %s\n' "$out/FLESHSHIFT-Windows-x64-playtest.zip"
ls -lh "$out/FLESHSHIFT-Windows-x64-playtest.zip" "$out/FLESHSHIFT.exe" "$out/FLESHSHIFT.pck"
