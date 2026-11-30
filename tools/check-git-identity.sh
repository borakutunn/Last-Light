#!/usr/bin/env bash
# Refuse a commit or push that would record an author or committer other than
# the identity in tools/git-identity.env.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=git-identity.env
source "${ROOT}/tools/git-identity.env"

if [[ -z "${IDENTITY_NAME:-}" || -z "${IDENTITY_EMAIL:-}" ]]; then
  echo "error: tools/git-identity.env must set IDENTITY_NAME and IDENTITY_EMAIL." >&2
  exit 1
fi

expected="${IDENTITY_NAME} <${IDENTITY_EMAIL}>"

die() {
  echo "error: $*" >&2
  exit 1
}

require_repo() {
  git -C "$ROOT" rev-parse --git-dir >/dev/null 2>&1 \
    || die "run this from the Last-Light git checkout."
}

identity_fields() {
  local ident="$1"
  local without_zone="${ident% *}"
  printf '%s\n' "${without_zone% *}"
}

env_matches() {
  local var="$1"
  local required="$2"
  if [[ -n "${!var:-}" && "${!var}" != "$required" ]]; then
    die "${var} is '${!var}'. Refusing to publish an author or committer other than ${expected}."
  fi
}

check_effective() {
  require_repo
  env_matches GIT_AUTHOR_NAME "$IDENTITY_NAME"
  env_matches GIT_COMMITTER_NAME "$IDENTITY_NAME"
  env_matches GIT_AUTHOR_EMAIL "$IDENTITY_EMAIL"
  env_matches GIT_COMMITTER_EMAIL "$IDENTITY_EMAIL"

  local local_name local_email author committer
  local_name="$(git -C "$ROOT" config --local --get user.name || true)"
  local_email="$(git -C "$ROOT" config --local --get user.email || true)"
  if [[ "$local_name" != "$IDENTITY_NAME" || "$local_email" != "$IDENTITY_EMAIL" ]]; then
    die "repository-local Git identity is '${local_name} <${local_email}>'. Refusing to let another Git identity, including the cloud default, author a commit. Run bash tools/setup.sh."
  fi

  author="$(identity_fields "$(git -C "$ROOT" var GIT_AUTHOR_IDENT)")"
  committer="$(identity_fields "$(git -C "$ROOT" var GIT_COMMITTER_IDENT)")"
  if [[ "$author" != "$expected" ]]; then
    die "effective author is '${author}', expected '${expected}'."
  fi
  if [[ "$committer" != "$expected" ]]; then
    die "effective committer is '${committer}', expected '${expected}'."
  fi
  echo "Git author and committer are ${expected}."
}

check_range() {
  local base="$1"
  local head_rev="$2"
  local skip_merges="${3:-}"
  require_repo
  if [[ "$base" =~ ^0+$ ]]; then
    echo "No previous commit on this push. Skipping the commit-range identity check."
    return 0
  fi
  git -C "$ROOT" rev-parse --verify "${base}^{commit}" >/dev/null 2>&1 \
    || die "base commit is not available: ${base}"
  git -C "$ROOT" rev-parse --verify "${head_rev}^{commit}" >/dev/null 2>&1 \
    || die "head commit is not available: ${head_rev}"

  local count=0
  local line sha an ae cn ce parents parent_count
  while IFS= read -r line || [[ -n "$line" ]]; do
    [[ -z "$line" ]] && continue
    IFS=$'\x1f' read -r sha an ae cn ce parents <<<"$line"
    if [[ "$skip_merges" == "--skip-merges" ]]; then
      parent_count="$(wc -w <<<"${parents}")"
      if (( parent_count > 1 )); then
        continue
      fi
    fi
    if [[ "$an" != "$IDENTITY_NAME" || "$ae" != "$IDENTITY_EMAIL" || "$cn" != "$IDENTITY_NAME" || "$ce" != "$IDENTITY_EMAIL" ]]; then
      die "commit ${sha} has author '${an} <${ae}>' and committer '${cn} <${ce}>'. Expected ${expected}."
    fi
    count=$((count + 1))
  done < <(git -C "$ROOT" log --format=$'%H%x1f%an%x1f%ae%x1f%cn%x1f%ce%x1f%P' "${base}..${head_rev}")
  echo "Checked ${count} commit(s) from ${base} to ${head_rev}."
}

case "${1:-effective}" in
  effective)
    check_effective
    ;;
  range)
    [[ $# -ge 3 ]] || die "usage: tools/check-git-identity.sh range <base> <head> [--skip-merges]"
    check_range "$2" "$3" "${4:-}"
    ;;
  *)
    die "unknown mode '${1}'. Use effective, or range <base> <head> [--skip-merges]."
    ;;
esac
