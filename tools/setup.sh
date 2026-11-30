#!/usr/bin/env bash
# Download, verify, and install the pinned Godot editor and Windows export template.
# Archives stay in the user cache. The editor and templates stay in the user data
# directory. Setup also applies the repository-local Git identity in
# tools/git-identity.env. Nothing else is written into the tracked checkout.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=lib.sh
source "${ROOT}/tools/lib.sh"

ensure_commands() {
  local missing=()
  local cmd
  for cmd in curl unzip sha512sum; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      missing+=("$cmd")
    fi
  done
  if ((${#missing[@]} == 0)); then
    return 0
  fi
  echo "Missing commands: ${missing[*]}"
  if command -v sudo >/dev/null 2>&1 && sudo -n true >/dev/null 2>&1 && command -v apt-get >/dev/null 2>&1; then
    echo "Installing ca-certificates, curl, unzip, and coreutils."
    sudo apt-get update
    sudo apt-get install -y --no-install-recommends ca-certificates curl unzip coreutils
  fi
  for cmd in curl unzip sha512sum; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      die "required command not found: ${cmd}. Install it, then rerun bash tools/setup.sh."
    fi
  done
}

download_verified() {
  local name="$1"
  local archive="$2"
  local expected="$3"
  local dest="$4"
  local url="${GODOT_DOWNLOAD_BASE}/${archive}"

  if [[ -f "$dest" ]]; then
    if sha512_matches "$dest" "$expected"; then
      echo "Cached ${name} matches the pinned SHA-512 digest."
      return 0
    fi
    echo "error: cached ${name} does not match the pinned SHA-512 digest. Removing it." >&2
    rm -f "$dest"
  fi

  local partial="${dest}.partial"
  rm -f "$partial"
  echo "Downloading ${name}"
  echo "  ${url}"
  if ! curl -fL --retry 5 --retry-delay 2 --connect-timeout 30 -o "$partial" "$url"; then
    rm -f "$partial"
    die "download failed for ${name}. This release is fetched from github.com and redirects to release-assets.githubusercontent.com."
  fi
  local actual
  actual="$(sha512_of "$partial")"
  if [[ "$actual" != "$expected" ]]; then
    rm -f "$partial"
    die "SHA-512 mismatch for ${name}. expected ${expected}, got ${actual}. The download was discarded."
  fi
  mv "$partial" "$dest"
  echo "Verified ${name}."
}

install_editor() {
  local cache="$1"
  local archive="${cache}/${GODOT_EDITOR_ARCHIVE}"
  local install_dir
  install_dir="$(godot_install_dir)"
  local editor
  editor="$(godot_editor_path)"
  mkdir -p "$install_dir"

  if [[ -x "$editor" ]]; then
    local actual
    actual="$("$editor" --version | tr -d '\r' | head -n 1)"
    if [[ "$actual" == "$GODOT_VERSION_STRING" ]]; then
      echo "Godot editor ${actual} is already installed."
      return 0
    fi
    echo "Replacing editor ${actual} with ${GODOT_VERSION_STRING}."
    rm -f "$editor"
  fi

  if [[ ! -s "$archive" ]]; then
    die "required editor archive is missing: ${archive}"
  fi
  echo "Extracting the Godot editor."
  unzip -q -o "$archive" "$GODOT_EDITOR_BINARY" -d "$install_dir"
  if [[ ! -f "$editor" ]]; then
    die "editor archive did not contain ${GODOT_EDITOR_BINARY}."
  fi
  chmod +x "$editor"
  local actual
  actual="$("$editor" --version | tr -d '\r' | head -n 1)"
  if [[ "$actual" != "$GODOT_VERSION_STRING" ]]; then
    die "installed editor version is ${actual}, expected ${GODOT_VERSION_STRING}."
  fi
}

install_windows_template() {
  local cache="$1"
  local archive="${cache}/${GODOT_TEMPLATES_ARCHIVE}"
  local templates_dir
  templates_dir="$(godot_templates_dir)"
  local template="${templates_dir}/${GODOT_WINDOWS_TEMPLATE}"
  local version_file="${templates_dir}/version.txt"

  if [[ -s "$template" && -f "$version_file" ]] && [[ "$(tr -d '\r\n' < "$version_file")" == "$GODOT_TEMPLATE_VERSION" ]]; then
    echo "Windows x86-64 release template ${GODOT_TEMPLATE_VERSION} is already installed."
    return 0
  fi

  if [[ ! -s "$archive" ]]; then
    die "required export-template archive is missing: ${archive}"
  fi

  local tmp
  tmp="$(mktemp -d)"
  echo "Extracting the Windows x86-64 release template from the verified archive."
  if ! unzip -q -o "$archive" \
    "templates/version.txt" \
    "templates/${GODOT_WINDOWS_TEMPLATE}" \
    -d "$tmp"; then
    rm -rf "$tmp"
    die "could not extract the Windows release template from ${GODOT_TEMPLATES_ARCHIVE}."
  fi
  if [[ ! -f "${tmp}/templates/version.txt" || ! -s "${tmp}/templates/${GODOT_WINDOWS_TEMPLATE}" ]]; then
    rm -rf "$tmp"
    die "export templates archive is missing templates/version.txt or templates/${GODOT_WINDOWS_TEMPLATE}."
  fi
  local found
  found="$(tr -d '\r\n' < "${tmp}/templates/version.txt")"
  if [[ "$found" != "$GODOT_TEMPLATE_VERSION" ]]; then
    rm -rf "$tmp"
    die "export templates version.txt is '${found}', expected '${GODOT_TEMPLATE_VERSION}'."
  fi

  rm -rf "$templates_dir"
  mkdir -p "$templates_dir"
  mv "${tmp}/templates/version.txt" "$version_file"
  mv "${tmp}/templates/${GODOT_WINDOWS_TEMPLATE}" "$template"
  rm -rf "$tmp"
  echo "Installed ${template}."
}

link_editor() {
  local editor="$1"
  mkdir -p "${HOME}/.local/bin"
  ln -sfn "$editor" "${HOME}/.local/bin/godot"
  if [[ -w /usr/local/bin ]]; then
    ln -sfn "$editor" /usr/local/bin/godot
    echo "Linked /usr/local/bin/godot."
  elif command -v sudo >/dev/null 2>&1 && sudo -n true >/dev/null 2>&1; then
    sudo ln -sfn "$editor" /usr/local/bin/godot
    echo "Linked /usr/local/bin/godot."
  else
    echo "note: /usr/local/bin is not writable here. tools/test.sh and tools/build.sh use the absolute editor path. ~/.local/bin/godot was linked."
  fi
}

configure_git_identity() {
  local identity="${ROOT}/tools/git-identity.env"
  if [[ ! -f "$identity" ]]; then
    die "required Git identity file is missing: ${identity}"
  fi
  # shellcheck source=git-identity.env
  source "$identity"
  if [[ -z "${IDENTITY_NAME:-}" || -z "${IDENTITY_EMAIL:-}" ]]; then
    die "tools/git-identity.env must set IDENTITY_NAME and IDENTITY_EMAIL."
  fi
  if ! git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1; then
    die "tools/setup.sh must run inside the Last-Light git checkout to set the Git identity."
  fi
  git -C "$ROOT" config --local user.name "$IDENTITY_NAME"
  git -C "$ROOT" config --local user.email "$IDENTITY_EMAIL"
  echo "Repository-local Git identity is ${IDENTITY_NAME} <${IDENTITY_EMAIL}>."
  bash "${ROOT}/tools/check-git-identity.sh"
}

configure_git_identity
ensure_commands

cache_dir="$(godot_cache_dir)"
mkdir -p "$cache_dir"

download_verified \
  "Godot editor" \
  "$GODOT_EDITOR_ARCHIVE" \
  "$GODOT_EDITOR_SHA512" \
  "${cache_dir}/${GODOT_EDITOR_ARCHIVE}"

download_verified \
  "Godot export templates" \
  "$GODOT_TEMPLATES_ARCHIVE" \
  "$GODOT_TEMPLATES_SHA512" \
  "${cache_dir}/${GODOT_TEMPLATES_ARCHIVE}"

install_editor "$cache_dir"
install_windows_template "$cache_dir"
editor="$(godot_editor_path)"
link_editor "$editor"

echo "Ready."
echo "  version: ${GODOT_VERSION_STRING}"
echo "  editor: ${editor}"
echo "  templates: $(godot_templates_dir)"
echo "  cache: ${cache_dir}"
