#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/home/.local/bin"
export MOCK_LOG="$tmp/args" MOCK_HOME="$tmp/home" MOCK_BIN="$tmp/bin"
cat > "$tmp/bin/proot-distro" <<'MOCK'
#!/usr/bin/env bash
set -eu
printf '%s\n' "$@" > "$MOCK_LOG"
[[ $1 == login && $3 == --user && $5 == -- && $6 == /bin/sh && $7 == -c ]]
[[ ${MOCK_PROOT_FAIL:-0} == 0 ]] || exit 9
export HOME="$MOCK_HOME" PATH="$MOCK_BIN:$PATH"
exec /bin/sh -c "$8"
MOCK
cat > "$tmp/bin/getconf" <<'MOCK'
#!/bin/sh
[ "${MOCK_LIBC_FAIL:-0}" = 0 ] || exit 1
printf 'glibc 2.36\n'
MOCK
cat > "$tmp/bin/curl" <<'MOCK'
#!/usr/bin/env bash
set -eu
[[ ${MOCK_DOWNLOAD_FAIL:-0} == 0 ]] || exit 22
[[ $4 == -fsSL && $5 == https://claude.ai/install.sh && $6 == -o ]]
cat > "$7" <<'INSTALL'
#!/usr/bin/env bash
set -eu
cat > "$HOME/.local/bin/claude" <<'CLAUDE'
#!/bin/sh
if [ "${1:-}" = --version ]; then printf '2.1.341 (Claude Code)\n'; else printf 'interactive mock\n'; fi
CLAUDE
chmod +x "$HOME/.local/bin/claude"
INSTALL
MOCK
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH"
expect_fail() { if "$@" >"$tmp/out" 2>&1; then echo "unexpected success: $*" >&2; exit 1; fi; }
bash -n install.sh
expect_fail bash install.sh bad ubuntu
expect_fail bash install.sh install 'ubuntu;id'
expect_fail bash install.sh install ubuntu 'dev;id'
expect_fail bash install.sh verify ubuntu
MOCK_LIBC_FAIL=1 expect_fail bash install.sh install ubuntu
MOCK_DOWNLOAD_FAIL=1 expect_fail bash install.sh install ubuntu
MOCK_PROOT_FAIL=1 expect_fail bash install.sh install ubuntu
bash install.sh install ubuntu dev | grep -q '2.1.341'
grep -qx dev "$MOCK_LOG"
bash install.sh verify ubuntu dev | grep -q '2.1.341'
MOCK_DOWNLOAD_FAIL=1 bash install.sh install ubuntu dev | grep -q TERMINOW_ALREADY=1
bash install.sh launch ubuntu dev | grep -q 'interactive mock'
echo 'PASS: 13 checks (mock only)'
