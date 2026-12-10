# Claude TermiNow compatibility installer (experimental)

Independent wrapper for Claude Code inside an existing PRoot Linux guest (Ubuntu/Debian, glibc). No Anthropic binaries are redistributed or modified. Not an official Anthropic project. The Linux guest wrapper is separate from the experimental, pinned Android-native JavaScript route below. Interactive performance and compatibility on physical devices remain unverified.

## Android Native Local Terminal (no PRoot)

`install-native.sh` is an explicit opt-in legacy route using the official npm package at 2.1.112, isolated from existing installations. Newer versions use incompatible native binaries on Android according to upstream issue #50270. This older version may lack newer security fixes and features; do not treat it as a production-ready or supported release. No automatic migration, overwrite of existing commands, or fallback to a guest.

```sh
bash install-native.sh install
bash install-native.sh verify
bash install-native.sh launch
```

Node.js and npm must already be available (`pkg install nodejs-lts` if needed). Launch disables automatic updates for this process. Real Android ARM64 testing, authentication, and security review are still required.

## Optional separate Linux guest route

Inspect `install.sh` before running. Use the same existing guest and user for every command.

```sh
proot-distro list
bash install.sh install ubuntu
bash install.sh verify ubuntu
bash install.sh launch ubuntu
```

Replace `ubuntu` with the actual alias and append the existing guest username (e.g. `dev`) when appropriate. Default guest user is `root` (not Android root). No new distro, remote server, credential copying, npm policy modification, or native command overwrite. Guest curl and bash are required. The official upstream installer is downloaded over HTTPS. Guest authentication may be required; no automatic migration. PRoot is not a security sandbox. Launch occurs in the guest workspace.

## Tests

```sh
bash tests/mock-test.sh
```

Offline host-side tests, not a real Android acceptance test. Before app integration, validate ARM64 install, verify, interactive launch, authentication, workspace access, repeat install and resume on a physical device. No release build or Play upload is part of this repository.

Upstream compatibility report: https://github.com/anthropics/claude-code/issues/50270

## Physical-device evidence — 2026-12-10

Owner confirmed manual installation of `@anthropic-ai/claude-code@2.1.112` with npm under `$HOME/.local` on Android 17 ARM64, `DISABLE_AUTOUPDATER=1`, successful `claude --version` and interactive welcome with existing sign-in. This confirms the manual native route, not the isolated wrapper or a model request. TermiNow integration is tracked in dynaz/terminow PR #171. Legacy security limitations remain.
