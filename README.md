# Claude TermiNow compatibility installer (experimental)

Independent wrapper for Claude Code inside an existing PRoot Linux guest (Ubuntu/Debian, glibc). No Anthropic binaries are redistributed or modified. Not an official Anthropic project. Android-native execution is not supported by this wrapper; interactive performance and compatibility on physical devices remain unverified.

## Use in Android Local Terminal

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
