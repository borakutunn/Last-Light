#!/usr/bin/env bash
# Export a native Windows x86-64 release. The executable is gitignored under build/.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib.sh
source "${ROOT}/tools/lib.sh"

editor="$(require_editor)"
templates="$(godot_templates_dir)"
template="${templates}/${GODOT_WINDOWS_TEMPLATE}"
version_file="${templates}/version.txt"
if [[ ! -s "$template" || ! -f "$version_file" ]]; then
  die "Windows export template is missing. Run: bash tools/setup.sh"
fi
if [[ "$(tr -d '\r\n' < "$version_file")" != "$GODOT_TEMPLATE_VERSION" ]]; then
  die "Windows export template version is not ${GODOT_TEMPLATE_VERSION}. Run: bash tools/setup.sh"
fi

echo "Using ${editor}"
echo "Using template ${template}"

import_log="$(mktemp)"
echo "Importing the project before export."
if ! "$editor" --headless --path "$ROOT" --import >"$import_log" 2>&1; then
  cat "$import_log" >&2
  die "headless import failed before export."
fi

out="${ROOT}/build/TheLastLight.exe"
rm -rf "${ROOT}/build"
mkdir -p "${ROOT}/build"
export_log="$(mktemp)"
echo "Exporting Windows x86-64 release to build/TheLastLight.exe."
if ! "$editor" --headless --path "$ROOT" --export-release "Windows Desktop" "$out" >"$export_log" 2>&1; then
  cat "$export_log" >&2
  die "Windows export failed. See the log above."
fi
cat "$export_log"
if grep -E -q 'ERROR:|Export failed|No export template' "$export_log"; then
  die "Windows export reported an error. See the log above."
fi
if [[ ! -s "$out" ]]; then
  die "Windows export did not write ${out}."
fi

signature="$(python3 -c 'import pathlib,sys; print(pathlib.Path(sys.argv[1]).read_bytes()[:2].decode("latin1"))' "$out")"
if [[ "$signature" != "MZ" ]]; then
  die "build/TheLastLight.exe does not start with a Windows MZ header (got ${signature})."
fi

echo "Windows x86-64 release export passed."
echo "  ${out}"
echo "  bytes: $(wc -c < "$out" | tr -d ' ')"
