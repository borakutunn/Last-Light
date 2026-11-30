#!/usr/bin/env bash
# Shared helpers for the pinned Godot toolchain. Source this file; do not execute it.

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  echo "error: source tools/lib.sh; do not execute it" >&2
  exit 1
fi

if [[ -z "${ROOT:-}" ]]; then
  echo "error: ROOT must be set before sourcing tools/lib.sh" >&2
  return 1
fi

# shellcheck source=godot-pin.env
source "${ROOT}/tools/godot-pin.env"

die() {
  echo "error: $*" >&2
  exit 1
}

godot_cache_dir() {
  echo "${XDG_CACHE_HOME:-${HOME}/.cache}/last-light/godot/${GODOT_RELEASE}"
}

godot_install_dir() {
  echo "${XDG_DATA_HOME:-${HOME}/.local/share}/last-light/godot/${GODOT_RELEASE}"
}

godot_templates_dir() {
  echo "${XDG_DATA_HOME:-${HOME}/.local/share}/godot/export_templates/${GODOT_TEMPLATE_VERSION}"
}

godot_editor_path() {
  echo "$(godot_install_dir)/${GODOT_EDITOR_BINARY}"
}

sha512_of() {
  sha512sum "$1" | awk '{print $1}'
}

sha512_matches() {
  local file="$1"
  local expected="$2"
  [[ "$(sha512_of "$file")" == "$expected" ]]
}

require_editor() {
  local editor
  editor="$(godot_editor_path)"
  if [[ ! -x "$editor" ]]; then
    die "pinned Godot editor is not installed at ${editor}. Run: bash tools/setup.sh"
  fi
  local actual
  actual="$("$editor" --version | tr -d '\r' | head -n 1)"
  if [[ "$actual" != "$GODOT_VERSION_STRING" ]]; then
    die "pinned Godot editor mismatch. expected ${GODOT_VERSION_STRING}, got ${actual}. Run: bash tools/setup.sh"
  fi
  printf '%s\n' "$editor"
}
