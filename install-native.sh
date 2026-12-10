#!/usr/bin/env bash
# Experimental legacy JavaScript route. No PRoot, no binary patching.
set -euo pipefail
version=2.1.112
root="$HOME/.local/share/claude-terminow/native-$version"
bin="$root/bin/claude"
fail() { printf "claude_terminow: %s\n" "$*" >&2; exit 1; }
[[ $# -ge 1 ]] || fail "Usage: bash install-native.sh {install|verify|launch} [Claude arguments for launch]"
action=$1; shift
case "$action" in install|verify) [[ $# -eq 0 ]] || fail "Unexpected arguments";; launch) ;; *) fail "Unknown action";; esac
[[ -n ${PREFIX:-} && -x "$PREFIX/bin/pkg" ]] || fail "Run in Android Local Terminal (Termux), not Linux guest."
command -v node >/dev/null || fail "Install Node.js using pkg install nodejs-lts first."
[[ $(node -p "process.platform + \":\" + process.arch") == android:arm64 ]] || fail "Only Android ARM64 is covered by this experimental route."
export DISABLE_AUTOUPDATER=1
verify() { local out; out=$("$bin" --version) || return; [[ $out == "$version" || $out == "$version "* ]] || { printf "Unexpected version: %s\n" "$out" >&2; return 1; }; printf "%s\n" "$out"; }
case "$action" in
  install)
    if [[ -x "$bin" ]] && verify; then exit 0; fi
    command -v npm >/dev/null || fail "npm is required."
    printf "%s\n" "Experimental legacy version $version: newer security fixes and features may be missing."
    printf "%s\n" "TERMINOW_STAGE=installing"
    npm install --prefix "$root" -g "@anthropic-ai/claude-code@$version"
    printf "%s\n" "TERMINOW_STAGE=verifying"
    verify
    ;;
  verify) verify ;;
  launch) verify >/dev/null; exec "$bin" "$@" ;;
esac
