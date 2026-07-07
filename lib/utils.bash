#!/usr/bin/env bash

set -euo pipefail

# shellcheck disable=SC2034
VACUUM_REPOSITORY_URL="https://github.com/daveshanley/vacuum.git"
# shellcheck disable=SC2034
VACUUM_RELEASE_BASE_URL="https://github.com/daveshanley/vacuum/releases/download"

fail() {
  printf "error: %s\n" "$*" >&2
  exit 1
}

require_command() {
  command -v "$1" >/dev/null 2>&1 || fail "missing required command: $1"
}

sort_semver() {
  awk -F. '
    /^[0-9]+[.][0-9]+[.][0-9]+$/ {
      printf "%08d.%08d.%08d %s\n", $1, $2, $3, $0
    }
  ' | sort | awk '{print $2}'
}

download_file() {
  local url="$1"
  local destination="$2"
  local tmp

  mkdir -p "$(dirname -- "$destination")"
  tmp="$(mktemp "$destination.tmp.XXXXXX")"

  if ! curl -fsSL --retry 3 --retry-delay 1 -o "$tmp" "$url"; then
    rm -f "$tmp"
    return 1
  fi

  [[ -s "$tmp" ]] || {
    rm -f "$tmp"
    return 1
  }

  mv "$tmp" "$destination"
}

vacuum_os() {
  case "$(uname -s)" in
  Darwin)
    printf "darwin"
    ;;
  Linux)
    printf "linux"
    ;;
  MINGW* | MSYS* | CYGWIN*)
    printf "windows"
    ;;
  *)
    fail "unsupported operating system: $(uname -s)"
    ;;
  esac
}

vacuum_arch() {
  case "$(uname -m)" in
  x86_64 | amd64)
    printf "x86_64"
    ;;
  arm64 | aarch64)
    printf "arm64"
    ;;
  i386 | i686)
    printf "i386"
    ;;
  *)
    fail "unsupported architecture: $(uname -m)"
    ;;
  esac
}

vacuum_asset_name() {
  local version="$1"

  printf "vacuum_%s_%s_%s.tar.gz" "$version" "$(vacuum_os)" "$(vacuum_arch)"
}

sha256() {
  local file="$1"

  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$file" | awk '{print $1}'
  elif command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$file" | awk '{print $1}'
  else
    fail "missing required command: sha256sum or shasum"
  fi
}

verify_checksum() {
  local checksums_file="$1"
  local asset_file="$2"
  local asset_name
  local expected
  local actual

  asset_name="$(basename -- "$asset_file")"
  expected="$(awk -v name="$asset_name" '$2 == name {print $1}' "$checksums_file")"
  [[ -n "$expected" ]] || fail "checksum for $asset_name not found"

  actual="$(sha256 "$asset_file")"
  [[ "$actual" == "$expected" ]] || fail "checksum mismatch for $asset_name"
}
