#!/bin/sh
# limit-buddy installer for macOS.
#   curl -fsSL https://github.com/bsitkoff/limit-buddy-install/releases/latest/download/install.sh | sh
set -eu

BASE="${LB_INSTALL_BASE:-https://github.com/bsitkoff/limit-buddy-install/releases/latest/download}"

say() { printf '%s\n' "$*"; }
fail() { printf 'limit-buddy install stopped: %s\n' "$*" >&2; exit 1; }


main() {
  [ "$(uname -s)" = "Darwin" ] || fail "this installer is for macs. on windows, use the powershell one-liner."

  case "$(uname -m)" in
    arm64|aarch64) asset="limit-buddy-mac-arm64" ;;
    x86_64) asset="limit-buddy-mac-intel" ;;
    *) fail "i don't recognize this kind of mac ($(uname -m))." ;;
  esac

  tmp="$(mktemp -d "${TMPDIR:-/tmp}/limit-buddy.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT

  say "downloading limit-buddy..."
  curl -fsSL "$BASE/$asset" -o "$tmp/$asset" || fail "couldn't download the program. check your internet and try again."
  curl -fsSL "$BASE/SHA256SUMS.txt" -o "$tmp/SHA256SUMS.txt" || fail "couldn't download the checksum list. check your internet and try again."

  say "checking the download..."
  want="$(awk -v a="$asset" '{ f=$2; sub(/^\*/, "", f); if (f == a) { print $1; exit } }' "$tmp/SHA256SUMS.txt")"
  [ -n "$want" ] || fail "the checksum list doesn't mention $asset."
  got="$(shasum -a 256 "$tmp/$asset" | awk '{ print $1 }')"
  [ "$want" = "$got" ] || fail "the download didn't match its checksum, so i didn't install it. try again in a minute."

  chmod +x "$tmp/$asset"
  xattr -d com.apple.quarantine "$tmp/$asset" 2>/dev/null || true

  say "starting setup..."
  say ""
  if (: </dev/tty) 2>/dev/null; then
    "$tmp/$asset" setup </dev/tty
  else
    "$tmp/$asset" setup
  fi

  installed="$HOME/Library/Application Support/limit-buddy/bin/limit-buddy"
  [ -x "$installed" ] || return 0
  say ""
  say "all set. to check on limit-buddy later, paste these into Terminal:"
  say "  \"$installed\" doctor"
  say "  \"$installed\" uninstall"
}

main "$@"
