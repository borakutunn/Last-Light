#!/usr/bin/env bash
# Fresh headless import and smoke check. This does not play the game or open a window.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib.sh
source "${ROOT}/tools/lib.sh"

editor="$(require_editor)"
echo "Using ${editor}"
echo "$("$editor" --version | tr -d '\r' | head -n 1)"

rm -rf "${ROOT}/.godot"
import_log="$(mktemp)"
echo "Importing the project."
if ! "$editor" --headless --path "$ROOT" --import >"$import_log" 2>&1; then
  cat "$import_log" >&2
  die "headless import failed. See the log above."
fi
cat "$import_log"
if grep -E -q 'SCRIPT ERROR:|Parse Error:|Failed to load script' "$import_log"; then
  die "headless import reported a script error."
fi

smoke_log="$(mktemp)"
echo "Running the headless smoke test."
if ! "$editor" --headless --path "$ROOT" -s res://tests/smoke.gd >"$smoke_log" 2>&1; then
  cat "$smoke_log" >&2
  die "smoke test failed. See the log above."
fi
cat "$smoke_log"
if ! grep -q '^SMOKE_OK ' "$smoke_log"; then
  die "smoke test exited 0 without printing SMOKE_OK."
fi

boot_log="$(mktemp)"
echo "Booting the main scene headless for one frame."
if ! "$editor" --headless --path "$ROOT" --quit-after 1 >"$boot_log" 2>&1; then
  cat "$boot_log" >&2
  die "headless main-scene boot failed. See the log above."
fi
cat "$boot_log"
if grep -E -q 'SCRIPT ERROR:|Parse Error:|Failed to load script' "$boot_log"; then
  die "headless main-scene boot reported a script error."
fi

echo "Headless import and smoke test passed."
echo "A visible window, gameplay, and integrated-GPU performance were not tested."
