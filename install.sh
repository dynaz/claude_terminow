#!/usr/bin/env bash
# Independent compatibility wrapper; upstream binaries are not redistributed.
set -euo pipefail
usage() { printf '%s\n' 'Usage: bash install.sh {install|verify|launch} [distro] [guest-user]' 'Uses an existing PRoot Linux guest. Defaults: ubuntu, root.'; }
fail() { printf 'claude_terminow: %s\n' "$*" >&2; exit 1; }
[[ $# -ge 1 && $# -le 3 ]] || { usage; exit 2; }
action=$1
alias_name=${2:-ubuntu}
guest_user=${3:-root}
[[ $alias_name =~ ^[a-zA-Z0-9][a-zA-Z0-9._-]*$ ]] || fail 'Invalid distro alias.'
[[ $guest_user =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]*$ ]] || fail 'Invalid guest user.'
case "$action" in install|verify|launch) ;; *) usage; exit 2;; esac
command -v proot-distro >/dev/null || fail 'PRoot-Distro not found. Configure an existing Local Linux environment first.'
case "$action" in
  install)
    printf 'TERMINOW_STAGE=checking\n'
    guest_script='set -eu
      export PATH="$HOME/.local/bin:$PATH"
      case "$(uname -m)" in aarch64|arm64|x86_64) ;; *) echo "Unsupported guest architecture" >&2; exit 23;; esac
      getconf GNU_LIBC_VERSION >/dev/null 2>&1 || { echo "A glibc Linux guest is required" >&2; exit 23; }
      if [ -x "$HOME/.local/bin/claude" ] && "$HOME/.local/bin/claude" --version; then
        echo TERMINOW_ALREADY=1
        exit 0
      fi
      command -v curl >/dev/null 2>&1 || { echo "Install curl inside this Linux guest first" >&2; exit 21; }
      command -v bash >/dev/null 2>&1 || { echo "Install bash inside this Linux guest first" >&2; exit 21; }
      tmp=$(mktemp)
      trap '\''rm -f "$tmp"'\'' EXIT
      trap '\''exit 130'\'' INT
      trap '\''exit 143'\'' TERM
      trap '\''exit 129'\'' HUP
      echo TERMINOW_STAGE=installing
      curl --proto "=https" --tlsv1.2 -fsSL https://claude.ai/install.sh -o "$tmp"
      bash "$tmp"
      echo TERMINOW_STAGE=verifying
      "$HOME/.local/bin/claude" --version'
    if ! proot-distro login "$alias_name" --user "$guest_user" -- /bin/sh -c "$guest_script"; then
      fail 'Installation or verification failed inside Linux. Check guest alias, user, dependencies, and the log.'
    fi
    ;;
  verify)
    proot-distro login "$alias_name" --user "$guest_user" -- /bin/sh -c 'exec "$HOME/.local/bin/claude" --version'
    ;;
  launch)
    exec proot-distro login "$alias_name" --user "$guest_user" -- /bin/sh -c 'exec "$HOME/.local/bin/claude"'
    ;;
esac
