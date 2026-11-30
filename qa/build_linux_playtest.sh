#!/usr/bin/env bash
# Builds a reproducible, standalone Linux x86_64 local playtest from the
# already installed Godot runtime, without downloaded export templates.
set -euo pipefail
project="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
output="${1:-$HOME/FLESHSHIFT-playtest}"
mkdir -p "$output"
output="$(cd "$output" && pwd)"
engine="$(command -v godot4)"
engine="$(readlink -f "$engine")"
[[ -x "$engine" ]] || { echo "Godot executable unavailable" >&2; exit 1; }
cd "$project"
# Export to a temporary file first: a failed build leaves the last working
# playtest .pck unchanged. Do not remove or overwrite userdata/.
pack_tmp="$output/.FLESHSHIFT-building-$$.pck"
smoke_home="$(mktemp -d)"
cleanup() { rm -f "$pack_tmp"; rm -rf "$smoke_home"; }
trap cleanup EXIT

echo "Compiling and exporting FLESHSHIFT playtest data..."
timeout 75 godot4 --headless --path . --editor --quit >/dev/null
if ! timeout 120 godot4 --headless --path . --export-pack "Linux Playtest" "$pack_tmp" >"$smoke_home/export.log" 2>&1; then
    tail -40 "$smoke_home/export.log" >&2
    exit 1
fi
[[ -s "$pack_tmp" ]] || { echo "Export pack is empty" >&2; exit 1; }
# Godot's editor-capable binary can also run a packed game via --main-pack.
# It is larger than an optimized export-template runner but needs no download.
if [[ ! -f "$output/FLESHSHIFT" ]] || ! cmp -s "$engine" "$output/FLESHSHIFT"; then
    cp "$engine" "$output/.FLESHSHIFT-runtime-$$"
    chmod 755 "$output/.FLESHSHIFT-runtime-$$"
    mv -f "$output/.FLESHSHIFT-runtime-$$" "$output/FLESHSHIFT"
fi

# Check the exported PCK from the standalone runtime *before* replacing the
# previous known-good playtest. The smoke uses a throwaway HOME for saves.
if ! (cd "$smoke_home" && XDG_DATA_HOME="$smoke_home/userdata" timeout 40 "$output/FLESHSHIFT" --headless --main-pack "$pack_tmp" --quit-after 15 >"$smoke_home/smoke.log" 2>&1); then
    tail -35 "$smoke_home/smoke.log" >&2
    exit 1
fi
if grep -E 'SCRIPT ERROR|Parse Error|ERROR:|Failed loading' "$smoke_home/smoke.log"; then
    echo "Packed game reported startup errors" >&2
    exit 1
fi
mv -f "$pack_tmp" "$output/FLESHSHIFT.pck"
mkdir -p "$output/userdata"
cat > "$output/Play-FLESHSHIFT.sh" <<'LAUNCH'
#!/usr/bin/env bash
set -euo pipefail
base="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$base/userdata"
# A standalone playtest profile: does not modify Godot editor save progress.
export XDG_DATA_HOME="$base/userdata"
cd "$base"
exec "$base/FLESHSHIFT" --main-pack "$base/FLESHSHIFT.pck" "$@"
LAUNCH
chmod 755 "$output/Play-FLESHSHIFT.sh"
cat > "$output/README.txt" <<'README'
FLESHSHIFT — Linux Playtest (development build)
================================================
Double-click Play-FLESHSHIFT.sh or run ./Play-FLESHSHIFT.sh in a terminal.
This is a Linux x86_64 local playtest, not a final release.

The package contains its own Godot runtime, so it does not require a Godot
installation. This build deliberately carries the full editor-capable
runtime because optimized export templates are not installed.

SAVES: The launcher stores playtest saves under ./userdata/ (separate from
the development editor's normal save). DO NOT delete ./userdata if you want
to keep your progress. Rebuilding the package preserves that directory.
If you move or share the game, omit ./userdata to start with a fresh save.

Controls: A/D move, Space jump, J attack, K morph, L super, Shift dodge,
Escape controls/pause. In-game prompts explain additional controls.

This was checked for successful package export and headless startup only.
Hands-on gameplay, balance and complete boss playthroughs remain necessary.
README
(cd "$output" && sha256sum FLESHSHIFT FLESHSHIFT.pck > SHA256SUMS.txt)
# Shareable archive deliberately excludes userdata/ so personal saves stay on
# the originating computer. Rebuild always keeps the local profile intact.
tar -czf "$output/FLESHSHIFT-linux-x86_64-playtest.tar.gz" -C "$output" \
    FLESHSHIFT FLESHSHIFT.pck Play-FLESHSHIFT.sh README.txt SHA256SUMS.txt
printf 'SUCCESS: standalone Linux playtest in %s\n' "$output"
printf 'Run: %s/Play-FLESHSHIFT.sh\n' "$output"
ls -lh "$output/FLESHSHIFT" "$output/FLESHSHIFT.pck" "$output/FLESHSHIFT-linux-x86_64-playtest.tar.gz"
