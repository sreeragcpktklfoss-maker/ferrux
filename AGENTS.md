# Ferrux — Agent Guidance

**A real Linux terminal on Android: bash, apt packages and multiple sessions.**
Repository: <https://github.com/FerraStack/ferrux>

## Quick Start Commands

| Action | Command |
|--------|---------|
| Format all sources | `cargo fmt --all --check` |
| Lint (clippy) | `cargo clippy --workspace --all-targets -- -D warnings` |
| Test workspace | `cargo test --workspace` |
| Android debug build | `cd android && ./gradlew assembleDebug` |
| Android emulator test APK (x86_64 only) | `cd android && ./gradlew assembleDebug -Pferrux.emulatorTestApk=true` |
| Build native libs (rust→so) | `scripts/build-native.sh` |
| Verify icon vectors | `python3 -I branding/icon/tools/test_verify.py` |
| Run CI screenshot audit | `bash scripts/test-ci-ui-audit.sh` |
| Run CI frame check | `python3 -I scripts/test-ci-frame.py` |
| Replay CI activity dump | `scripts/test-ci-activity.sh` |
| Update bootstrap | `pkg update && pkg upgrade` |
| Install package | `pkg install <package-name>` |

## Workspace Structure

The repo is a Rust workspace with these crates. All crates except `ferrux-android` and `ferrux-jni-core` must stay **free of Android framework dependencies** because Ferride reuses them.

| Crate | Purpose | Android Deps |
|-------|---------|--------------|
| `ferrux-env` | Layout constants (`APP_PACKAGE`, `PREFIX`, `HOME`), env building, bootstrap detection. | None |
| `ferrux-pty` | PTY allocation, process spawn/resize, exec modes (Direct vs system_linker). | None |
| `ferrux-session` | Session registry, poll(2) I/O thread, per-pid waiter threads, input queues. | None |
| `ferrux-term` | VT engine facade over alacritty_terminal: feed bytes, snapshot/damage, key/paste encoding, OSC events. | None |
| `ferrux-host` | API v1 core for client apps (spawning with pipes/PTY, process ownership, file ops in `$HOME`). Tested on Linux. | None |
| `ferrux-jni-core` | JNI_OnLoad, shared manager, attach-fd. Also lives in `libferruxterm.so`. | None |
| `ferrux-android` | Android glue: JNI bindings, native surface, session lifecycle. | **Android framework** |
| `ferrux-term-jni` | JNI wrapper for the terminal VT engine. | **Android framework** |

> **Never** add Android `use` dependencies to `ferrux-session`, `ferrux-pty`, or `ferrux-term`. They must remain compilable on Linux without the Android SDK.

### Always keep in sync:
- `crates/ferrux-env/src/lib.rs`: `APP_PACKAGE`, `PREFIX`, `HOME` constants
- `android/gradle.properties`: `ferrux.applicationId` (must match `APP_PACKAGE`)

### Build environment (new contributors):

```bash
# Install Rust toolchain
rustup toolchain add stable
rustup target add aarch64-linux-android x86_64-linux-android

# Install Android SDK/NDK
# - platforms;android-37.0, build-tools;36.0.0, ndk;30.0.16248370
# Set: sdk.dir=$HOME/Android/Sdk > android/local.properties

# Install cargo-ndk for native builds
cargo install cargo-ndk

# Build native libraries
scripts/build-native.sh

# Build debug APK
cd android && ./gradlew assembleDebug
```

## Application ID & Paths

- **Package name:** `dev.ferrux`
- **Prefix (where packages install):** `/data/data/dev.ferrux/files/usr`
- **Data dir:** `/data/data/dev.ferrux/files`
- **Home:** `/data/data/dev.ferrux/files/home`

These are defined in `crates/ferrux-env/src/lib.rs` and **must match** `android/gradle.properties` `ferrux.applicationId`. Change both together — the package name is effectively permanent once packages ship.

### Path constants (from `ferrux-env`):

| Constant | Value |
|---|---|
| `APP_PACKAGE` | `"dev.ferrux"` |
| `DATA_DIR` | `"/data/data/dev.ferrux/files"` |
| `FILES_DIR` | `"/data/data/dev.ferrux/files"` |
| `PREFIX` | `"/data/data/dev.ferrux/files/usr"` |
| `HOME` | `"/data/data/dev.ferrux/files/home"` |
| `SYSTEM_SHELL` | `"/system/bin/sh"` |

## Build & Deployment

### Rust core (Linux/macOS):

```bash
cargo fmt --all
cargo clippy --workspace --all-targets -- -D warnings
cargo test --workspace
```

### Android APK:

```bash
# From repo root:
echo "sdk.dir=$HOME/Android/Sdk" > android/local.properties
cd android
./gradlew assembleDebug   # runs cargo-ndk first (task :app:cargoNdkBuild)
# APK: android/app/build/outputs/apk/debug/app-debug.apk
```

### Native library alignment check (CI):

```bash
# 16 KB ELF alignment — released shared libraries must have LOAD segments
# aligned to 0x4000 or 0x10000
readelf="$ANDROID_SDK_ROOT/ndk/$NDK_VERSION/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf"
for so in android/app/src/main/jniLibs/*/libferrux.so android/terminal-view/src/main/jniLibs/*/libferruxterm.so; do
  ls -l "$so"
  "$readelf" -lW "$so" | awk '$1=="LOAD" { print; if ($NF != "0x4000" && $NF != "0x10000") bad=1 } END { exit bad }'
done
```

### Package management:

```bash
# Update all packages
pkg update && pkg upgrade

# Install a package (e.g., git, vim)
pkg install <package-name>

# Remove a package
pkg remove <package-name>

# List installed packages
pkg list --installed
```

### Debug vs release builds:

- **Debug:** applicationId `dev.ferrux.debug`, version suffix `-debug`. Installs beside released Ferrux; cannot take its place.
- **Release:** applicationId `dev.ferrux`. Uninstall any debug builds first.
- **Emulator test APK:** `./gradlew assembleDebug -Pferrux.emulatorTestApk=true` — x86_64 only, keeps `dev.ferrux` applicationId so the Linux environment works.

## Conventional Commits

All commits must use [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <description>
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `ci`.

Examples:
- `feat(term): add truecolor support`
- `fix(pty): resolve signal handling race`
- `docs(readme): update build instructions`
- `ci(github): add lint step`

## Design Changes

Architecture-level changes (engine, renderer, IPC, package layout) require a GitHub issue first. Reference `docs/RESEARCH.md` §12 for milestone tracking.

### Key hard constraints (never violate):

- **No Android dependencies** in `ferrux-session`, `ferrux-pty`, `ferrux-term`
- **APK must carry `libferrux.so`** but **must NOT carry `libferruxterm.so`** (second session manager)
- **16 KB ELF alignment** for released shared libraries
- **Bootstrap** on first run downloads bash, apt, coreutils into `/data/data/dev.ferrux/files/usr`
- **Without bootstrap**, sessions fall back to `/system/bin/sh`
- **Package prefix** is `/data/data/dev.ferrux/files/usr` — tied to app ID
- **Font:** JetBrains Mono 2.304, SIL OFL 1.1, ligatures disabled
- **Default theme:** Ferrux Night (palette in `AGENTS.md` / `crates/ferrux-term/src/color.rs`)

## Testing Quirks

- Tests spawn real `/bin/sh` processes through a PTY and check the terminal grid.
- UI audit scripts (`scripts/test-ci-ui-audit.sh`, `scripts/test-ci-activity.sh`) require the emulator or a connected device.
- CI runs three jobs:
  - **rust:** fmt, clippy, tests
  - **android:** cargo-ndk, assembleDebug, JVM unit tests, APK upload
  - **screenshots:** emulator UI checks (API 30 smoke, API 35 full)
- Emulator tests use `reactivecircus/android-emulator-runner` with API 30 (smoke) and API 35 (full).

## Termux Operational Guidance

### Opening URLs:

```bash
termux-open-url "https://example.com"
```

### Opening files:

```bash
termux-open file.pdf           # Opens with default app
termux-open --chooser image.jpg   # Choose app via selector
```

### Clipboard (OSC 52):

Ferrux asks first before writing to clipboard. Any program can write clipboard with OSC 52 (`printf "\e]52;c;<base64>\a"`). Reads URLs across wrapped lines; leaves out sentence punctuation and unbalanced brackets.

- To allow/deny without asking: change setting in Settings → Programs copying to the clipboard
- Writes over 1 MiB are ignored

### Notifications:

```bash
termux-notification -t "Title" -c "Content"
```

### Device info:

```bash
termux-battery-status         # Battery info
termux-wifi-connectioninfo    # WiFi info
termux-telephony-deviceinfo   # Device info
```

### Sharing:

```bash
termux-share -a send file.txt   # Share file
```

### Other useful commands:

```bash
termux-toast "message"        # Quick toast popup
termux-vibrate                # Vibrate device
termux-tts-speak "hello"      # Text to speech
termux-camera-photo out.jpg   # Take photo
```

### Storage setup:

```bash
# Grant access to /storage/emulated/0 (Downloads, Documents, etc.)
termux-setup-storage
```

### Notes:

- Termux:API app must be installed for `termux-*` commands
- Use `pkg install termux-api` for the command-line tools
- Storage permission needed for `/storage/emulated/0` access
- Termux clipboard API only supports text (no image clipboard)

### Troubleshooting:

| Issue | Fix |
|-------|-----|
| **Clipboard not working** | Ensure Termux:API is installed: `pkg install termux-api` |
| **Permission denied for shared storage** | Run `termux-setup-storage` once |
| **Node.js/npm installation fails** | Try: `npm cache clean --force` then reinstall |
| **SDK not found** | Create `android/local.properties` with `sdk.dir=$HOME/Android/Sdk` |
| **NDK not found** | Set `ANDROID_NDK_ROOT` and `ANDROID_NDK_HOME` |
| **Emulator won't start** | Enable KVM: `sudo modprobe kvm_intel` / `sudo modprobe kvm_amd` |
| **Color theme not applying** | Run `cargo fmt --all` to regenerate theme CSS |

## Important Constraints

- **License:** Apache-2.0. Do not copy code from termux-app or other GPL projects.
- **Debug builds:** Use applicationId `dev.ferrux.debug`; they install beside released Ferrux and cannot take its place.
- **Package prefix:** Packages are compiled for `/data/data/dev.ferrux/files/usr`. Changing the app ID requires recompiling all packages.
- **Bootstrap:** On first run, Ferrux downloads a bootstrap (bash, apt, coreutils) into `/data/data/dev.ferrux/files/usr`. Without it, sessions fall back to `/system/bin/sh`.
- **libferrux.so vs libferruxterm.so:** The APK must carry `libferrux.so` (terminal natives) but **must not** carry `libferruxterm.so` (that would indicate a second session manager).
- **16 KB ELF alignment:** Released shared libraries must have LOAD segments aligned to 0x4000 or 0x10000.
- **Font licensing:** Bundled JetBrains Mono 2.304 under SIL Open Font License 1.1. Keep `LICENSE` file updated if font changes.
- **Theme palette:** Ferrux Night uses specific 256-color palette — do not reorder indices arbitrarily.

## Package Development

Ferrux uses a fork of termux-packages (`FerraStack/ferrux-packages`) that provides Linux packages via `pkg install` inside the terminal. This is separate from the main ferrux repository but is integral to the terminal's Linux environment.

### Package Structure

- **Repository**: `FerraStack/ferrux-packages` (fork of `termux-play-store/termux-packages`)
- **CI**: `.github/workflows/ferrux-packages.yml` (in the ferrux-packages repo, not this repo)
- **Package list**: `ferrux/packages.txt` (in ferrux-packages repo)
- **Initial set** (PACKAGES.md §156-158): bootstrap (apt, bash, coreutils, curl, dash, findutils, gawk, grep, procps, psmisc, sed, tar, termux-exec, termux-tools, util-linux, nano, ca-certificates, openssl, less, git, python, vim, openssh) plus 128 source packages per architecture (aarch64 + x86_64) with dependencies

### Adding a New Package

1. **Add the name** to `ferrux-packages/ferrux/packages.txt` (or
   `ferrux-packages/termuxvoid/ferrux/packages.txt` for the termuxvoid channel)
2. **Stage a recipe** at `ferrux-packages/packages/<name>/build.sh` in this
   repository only if `FerraStack/ferrux-packages` does not already have one
3. **Declare dependencies** and confirm the package builds from an empty prefix
4. **Move the recipe** to `FerraStack/ferrux-packages` and run its CI to build
   and publish the package
5. **Update the bootstrap pin** in `crates/ferrux-env/src/bootstrap.rs` if the
   package is part of the bootstrap set

### Package Requirements

- Each recipe is `packages/<name>/build.sh` in termux-packages format
- Required metadata: `TERMUX_PKG_HOMEPAGE`, `TERMUX_PKG_DESCRIPTION`,
  `TERMUX_PKG_LICENSE`, `TERMUX_PKG_MAINTAINER`, `TERMUX_PKG_VERSION`,
  `TERMUX_PKG_SRCURL`, `TERMUX_PKG_SHA256`
- `TERMUX_PKG_SHA256` must be the real digest of the declared source archive
  (64 lowercase hex characters), never a placeholder
- Use `termux_step_*` hooks only when the default build steps are not enough
- Packages must produce valid deb822 control files (checked by
  `publish-repo.sh`)
- Source tarballs should be mirrored next to the repository before public
  release (RESEARCH.md §3.3)
- Every recipe directory must be listed in the matching `packages.txt`;
  `.github/workflows/package-lint.yml` enforces this

### Testing Packages in the Terminal

```bash
# Install a package
pkg install <package-name>

# Verify it works
which <command>
<command> --version

# In the emulator CI (API 30/smoke or API 35/full):
# pkg update && pkg install -y <package>
# Verify the package functions correctly in the terminal grid
```

### Known Gaps (PACKAGES.md §170-178)

- Packages' `postinst` scripts in the bootstrap are not run
- GPL source mirroring: sources should be mirrored next to the repository before public release
- `motd`, `termux-info` and other termux-tools texts still say "Termux"
- Multi-user and work profiles are unsupported (the prefix is fixed to user 0)

### Packages Provided by the Fork

Package recipes live in `FerraStack/ferrux-packages` under
`packages/<name>/build.sh`, in termux-packages format. They are not duplicated
in this repository: `ferrux-packages/` here contains the curated lists in
`ferrux/packages.txt` and `termuxvoid/ferrux/packages.txt`, plus recipes that
are not yet in the fork.

| Package | Purpose |
|---------|---------|
| `htop` | Interactive process viewer |
| `wget` | HTTP file download client |
| `jq` | JSON processor for API work |
| `git-delta` | Beautified git diff viewer |
| `make` | GNU make build system |
| `tree` | Directory tree viewer |
| `neovim` | Terminal text editor |
| `ripgrep` | Fast grep alternative |
| `fd` | Modern find alternative |
| `eza` | Modern `ls` replacement |
| `bat` | Syntax-highlighted `cat` |
| `fzf` | Fuzzy finder |
| `zoxide` | Smart `cd` replacement |
| `lazygit` | Terminal UI for git |
| `starship` | Fast shell prompt |
| `dust` | Modern `du` alternative |
| `procs` | Modern `ps` replacement |
| `bottom` | System monitor (`btm`); recipe staged in this repo (see below) |

Recipes for these already exist in the fork, but a recipe is not published
until its name is in the fork's `ferrux/packages.txt`. That file currently
lists only the bootstrap and the M3 curated set, so those are the names
`pkg install` can fetch today; the rest become installable after the name is
added there and its CI builds the package. The published index is
`repo-aarch64/Packages` in the fork's releases.

`bottom` has no fork recipe yet. Its staged recipe is
`ferrux-packages/packages/bottom/build.sh` in this repository; move it to
`FerraStack/ferrux-packages/packages/bottom/` and add `bottom` to that
repository's `ferrux/packages.txt` to publish it.

### Package Names to Use

Several names differ from their upstream projects:

| Use | Not | Notes |
|-----|-----|-------|
| `python` | `python3` | Termux package name |
| `python-pip` | `pip` | Installed alongside Python |
| `openjdk-21` | `openjdk` | Versioned JDK package |
| `nodejs` | `npm` | `nodejs` ships `node`, `npm` and `npx` |
| `golang` | `go` | Termux package name |
| `libsqlite` | `sqlite` | `sqlite` is a subpackage of `libsqlite` |
| `gnupg` | `gpg` | |
| `openssh` | `ssh`, `scp` | |
| `7zip` | `p7zip` | |

`gfortran` and `debugpy` are not Termux packages. Use `pip install debugpy`
inside the terminal; Fortran is not currently shipped.

#### How to Install

These are the target commands once the names are in the fork's build list:

```bash
pkg update && pkg upgrade
pkg install htop wget jq git-delta make tree neovim
pkg install python python-pip nodejs openjdk-21 cmake ninja
pkg install eza bat fzf zoxide lazygit starship dust procs ripgrep fd
```

Today the published repository covers the bootstrap and the M3 curated set
(`git`, `python`, `vim`, `openssh`, `openssl`, `ca-certificates` and the base
utilities); `pkg install git python` is the verified path used by the emulator
job.

#### Verify

```bash
which htop jq git-delta make tree nvim python pip node java cmake ninja
htop --version
jq --version
git delta --version
nvim --version
python --version
pip --version
node --version
java -version
cmake --version
ninja --version
```

### Recipe Format

Every recipe uses the termux-packages metadata variables:

- `TERMUX_PKG_HOMEPAGE`, `TERMUX_PKG_DESCRIPTION`, `TERMUX_PKG_LICENSE`,
  `TERMUX_PKG_MAINTAINER`
- `TERMUX_PKG_VERSION`, `TERMUX_PKG_SRCURL`, `TERMUX_PKG_SHA256`
- optional `TERMUX_PKG_DEPENDS`, `TERMUX_PKG_BUILD_DEPENDS`,
  `TERMUX_PKG_EXTRA_CONFIGURE_ARGS`, `TERMUX_PKG_BUILD_IN_SRC`
- `termux_step_*` functions only when the default build steps are not enough

The build system sets `$TERMUX_PREFIX` and the target architecture; recipes do
not pass `--prefix=/usr` themselves. `ferrux-packages/packages/bottom/build.sh`
is the reference in this repository, and the fork's `packages/` tree has many
more examples.

#### CI Integration

The ferrux-packages CI (`.github/workflows/ferrux-packages.yml`) will:
1. Build the packages listed in `ferrux/packages.txt` from an empty prefix
2. Publish the updated apt repositories (`repo-aarch64` and `repo-x86_64`)
3. Generate new bootstrap images if needed
4. Sign packages with the dedicated RSA 4096 signing key

**Note**: Building and publishing requires running that CI on
`FerraStack/ferrux-packages`. A recipe staged here (currently only
`ferrux-packages/packages/bottom/build.sh`) must be moved there before it can
be published.

### Android Development Environment Packages

Termux package names for Android development inside the terminal:

| Package | Purpose |
|---------|---------|
| `python` / `python-pip` | Python 3 scripting and automation |
| `openjdk-21` | JDK for Android SDK tools and Gradle builds |
| `cmake` | CMake for NDK native builds |
| `ninja` | Fast native builds |
| `clang` | C/C++ toolchain used by the NDK |

```bash
pkg update && pkg upgrade
pkg install python python-pip openjdk-21 cmake ninja clang
python --version
java -version
cmake --version
ninja --version
```

`adb` and `fastboot` are not Termux packages; run those on the host, not in
the terminal. See "Package Names to Use" above for the rest of the renames.

### Custom Repositories

termuxvoid is a secondary package channel for the Ferrux terminal, useful for
packages the default channel does not ship.

- **Package list**: `ferrux-packages/termuxvoid/ferrux/packages.txt`
- **Recipes**: `termuxvoid/packages/<name>/build.sh` in
  `FerraStack/ferrux-packages`, in termux-packages format
- **Names**: all entries are ordinary Termux package names; the fork builds the
  ones it has recipes for
- **CI**: `FerraStack/ferrux-packages` workflow, signed with
  `TERMUXVOID_APT_SIGNING_KEY` (separate from the default channel key)

Install packages the same way as the default channel:

```bash
pkg update && pkg upgrade
pkg install nodejs golang rust neovim emacs rsync 7zip
pkg install python-numpy python-scipy matplotlib
```

The complete, current list is `ferrux-packages/termuxvoid/ferrux/packages.txt`.
Do not add `python3`, `pip`, `gcc`, `p7zip`, `gpg`, `ssh`, `xorg` or
`android-sdk`: those are not Termux package names. Use the names in the rename
table above (`python`, `python-pip`, `clang`, `7zip`, `gnupg`, `openssh`,
`libwayland`).

### GitHub Actions for Package Building (ferrux-packages)

The packages CI runs on `ubuntu-latest` with 3 chained build segments (matrix
aarch64 + x86_64):

1. **Restore published debs** (`ferrux/fetch-repo.sh`)
2. **Build missing packages** + dependencies one at a time (`build-package.sh`)
3. **Publish the repo** (`publish-repo.sh`)
4. **Stop condition**: after 5h 15min (cold build gets ~16h across segments)
5. **Later runs**: only rebuild what changed
6. **Bootstrap generation**: `scripts/generate-bootstraps.sh` assembles
   `bootstrap-<arch>.zip` from the published repo
7. **Signing**: RSA 4096 key; private key only as Actions secret
   `FERRUX_APT_SIGNING_KEY`
8. **Publish bootstrap**: new `bootstrap-YYYY.MM.DD-rN` release + bump pin

## GitHub Actions for Linux Environment Utilization

The repository uses GitHub Actions extensively to utilize the Linux environment for building, testing, and deploying Ferrux. Below are the current workflows and how they leverage the Linux environment:

### `.github/workflows/ci.yml` — Main CI

**Runs on**: `ubuntu-latest`

- **Rust job**: `cargo fmt --all --check`, `cargo clippy --workspace --all-targets -- -D warnings`, `cargo test --workspace`
- **Android job**: `cargo-ndk`, `./gradlew assembleDebug`, JVM unit tests, emulator UI checks (API 30 smoke, API 35 full)
- **CI scripts**: `bash scripts/test-ci-ui-audit.sh`, `python3 -I scripts/test-ci-frame.py`, `scripts/test-ci-activity.sh`
- **Utilization**: Cross-compiles Rust for Android (`cargo-ndk`), runs real `/bin/sh` processes through PTY for terminal grid tests

### `.github/workflows/publish.yml` — Publish Libraries

**Runs on**: `ubuntu-latest`

- **Purpose**: Publish reusable Rust libraries to GitHub Packages (group `dev.ferrux`)
- **Libraries**: `terminal-view` (terminal widget + libferruxterm.so), `ferrux-client` (Ferrux API AIDL + Kotlin client)
- **Build native libraries**: `scripts/build-native.sh` (rust→so for aarch64/x86_64 via `cargo-ndk`)
- **Triggers**: push to `main`, or tags `v*`
- **Utilization**: Cross-compilation for Android targets, Java/Kotlin publishing via Gradle

### `.github/workflows/release.yml` — Release APK/AAB

**Runs on**: `ubuntu-latest`

- **Tags**: `v*`
- **Builds**: release APK/AAB with Gradle, signs with production keystore (secrets)
- **Verification**: alignment (`zipalign`), signatures (`apksigner`), SHA256SUMS generation
- **Publish**: GitHub Release with APK, AAB, and checksums
- **Utilization**: Full release pipeline on Linux, keystore management via secrets, artifact uploading

### `.github/workflows/build-glibc.yml` — Build glibc Runtime

**Runs on**: `ubuntu-latest` (workflow dispatch)

- **Inputs**: `glibc_version` (default: `2.44`; 2.39 fails on the runner's GCC 15, sourceware bug 31928), `package_name` (default: `dev.ferrux`)
- **Cross-compiles glibc** for `aarch64-linux-gnu` / `x86_64-linux-gnu`
- **Prefix**: installs to `/data/data/<package_name>/files/glibc`
- **Strips debug symbols**: ~150MB → ~25MB (observed: 25.8MB aarch64, 26.9MB x86_64)
- **Utilization**: Provides glibc for the linker64 that Android uses to execute programs in the app data directory
- **Output**: Uploads `ferrux-glibc-<arch>.tar.gz` as artifact

### `.github/workflows/package-lint.yml` — Package Build Script Lint

**Runs on**: `ubuntu-latest` (pushes and PRs touching `ferrux-packages/**`, plus `workflow_dispatch`)

- **Purpose**: Static validation of every staged recipe `build.sh` before the package CI spends hours building it
- **Checks**: required `TERMUX_PKG_*` metadata, a 64-hex `TERMUX_PKG_SHA256`, `bash -n` syntax, `shellcheck --severity=error`, and presence in the matching `packages.txt`
- **Channels**: `ferrux-packages/packages` + `ferrux/packages.txt`; `ferrux-packages/termuxvoid/packages` + `termuxvoid/ferrux/packages.txt`
- **Utilization**: no SDK or device needed; the job finishes in about a minute

### `.github/workflows/package-verify.yml` — Package Source Verification

**Runs on**: `ubuntu-latest` (Mondays 03:00 UTC, plus `workflow_dispatch`)

- **Purpose**: Re-download each `TERMUX_PKG_SRCURL` archive and compare its SHA-256 with `TERMUX_PKG_SHA256` in `build.sh`
- **Matrix**: one job per staged recipe directory (currently 1: `bottom`), `fail-fast: false` so every failure is reported
- **Why**: catches placeholder checksums, upstream re-uploads and stale pins without running a full package build
- **Utilization**: downloads happen only on the runner; nothing is cached, published or written back

### Utilizing the Linux Environment: Best Practices

1. **Use `ubuntu-latest` for all build/CI** - has necessary tools (cargo, gcc, make, Python, cargo-ndk)
2. **Cross-compile, don't build natively on Android** - use `cargo-ndk` for Rust, `build-glibc.yml` for glibc
3. **Test on real emulators** - API 30 (smoke tests) and API 35 (full UI checks) with `reactivecircus/android-emulator-runner`
4. **Build from empty prefix** - ferrux-packages CI and native builds ensure clean builds without leftovers
5. **Use artifacts for debugging** - upload APKs, native mappings, glibc archives for later analysis and offline debugging
6. **Cache dependencies** - `Swatinem/rust-cache` for Cargo, `android-actions/setup-android` for SDK/NDK paths
7. **Respect timeout limits** - 45min for release builds, 10min for publish jobs, 60min for screenshot jobs
8. **Use environment variables** - `NDK_VERSION`, `CARGO_TERM_COLOR`, `FERRUX_*` are already configured in workflow env
9. **Leverage matrix builds** - for multi-arch (aarch64 + x86_64) builds across CI jobs
10. **Keep secrets out of source** - signing keys, keystore passwords stored in OpenCode secrets, not in code

### Linux Environment Commands for Terminal Use

After bootstrap installation, these `pkg` commands are available in the Ferrux terminal:

```bash
# Update all packages
pkg update && pkg upgrade

# Install a package (examples)
pkg install git           # version control
pkg install python        # Python 3 programming
pkg install vim           # text editor
pkg install curl          # HTTP client
pkg install openssh       # SSH client/server
pkg install nodejs        # Node.js runtime
pkg install jq            # JSON processor
pkg install tree          # directory tree viewer
pkg install htop          # process monitor
pkg install wget          # HTTP client (alternative to curl)
pkg install rsync         # file synchronization
pkg install sqlite        # SQL database library
pkg install ffmpeg        # multimedia processing
pkg install tmux          # terminal multiplexer (if available)

# Remove a package
pkg remove <package-name>

# Search for packages
pkg search <term>

# List installed packages
pkg list --installed

# Show package info
pkg show <package-name>
```

### Integrating New Packages with CI

When adding a new package to ferrux-packages:

1. **Add package name** to `ferrux/packages.txt`
2. **Create build recipe** following termux-packages conventions
3. **Run the ferrux-packages CI** - it will build the package and update the repository
4. **Test in the terminal** - use `pkg install <name>` inside a Ferrux emulator session
5. **Verify in CI** - the emulator job (`scripts/ci-screenshots.sh`) starts from fresh install and asserts `$PREFIX` is correct, then runs `pkg update && pkg install -y <new-package>` and verifies it works
6. **Update bootstrap pin** if needed - per `crates/ferrux-env/src/bootstrap.rs`
7. **Document the package** - add to any package listings or wikis if it has special requirements

### CI Scripts for Terminal Environment

| Script | Purpose | Requirements |
|--------|---------|--------------|
| `scripts/test-ci-ui-audit.sh` | Full UI audit checks | Emulator, API 30 or 35 |
| `scripts/test-ci-frame.py` | Frame check script | Python 3 |
| `scripts/test-ci-activity.sh` | Activity dump parser replay | Emulator |
| `scripts/ci-screenshots.sh` | Take screenshots in emulator | APK, API level, mode (smoke/full) |
| `scripts/ci-api.sh` | Cross-app API test | API APKs, package names |
| `scripts/build-native.sh` | Build native libraries | Rust toolchain, cargo-ndk, NDK |
| `scripts/generate-bootstraps.sh` | Generate bootstrap zips | Published repo |

### Example: Full Package Addition Workflow

```bash
# 1. In ferrux-packages repo:
#    Add "nano" to packages.txt

# 2. Create build recipe:
#    ferrux-packages/packages/nano/build.sh
#    (follow termux-packages build.sh template)

# 3. Trigger CI:
#    Push to main in ferrux-packages repo
#    The 3-segment build will process 'nano' and publish updated repos

# 4. Wait for CI completion (~1.5h cold build, later faster)

# 5. In Ferrux terminal (emulator or device):
#    pkg update && pkg install -y nano
#    Verify: nano works in the terminal

# 6. Verify CI test passes:
#    The emulator job will install from fresh, install nano, and check it works

# 7. Update AGENTS.md if documenting the new package
```

## Key Files

- `README.md` — overview, features, architecture diagram, building, CI
- `CONTRIBUTING.md` — contributing guidelines, debug builds, emulator test APKs
- `docs/RESEARCH.md` — architecture and design notes, MVP milestones
- `docs/API.md` — Ferrux API contract (for Ferride and other FerraStack apps)
- `docs/PACKAGES.md` — available packages and package naming conventions
- `docs/REUSE.md` — publishing guidelines for libraries
- `.github/workflows/ci.yml` — full CI pipeline
- `.github/workflows/package-lint.yml` — static validation of package build scripts
- `.github/workflows/package-verify.yml` — weekly source checksum verification
- `branding/icon/tools/test_verify.py` — icon vector verification script
- `scripts/build-native.sh` — native library build script
- `crates/ferrux-env/src/lib.rs` — layout constants and env building
- `android/gradle.properties` — Android project settings
- `rustfmt.toml` — Rust formatting configuration
## Quick-Start Guide for Ferrux Development Environment

Run these commands inside a release Ferrux terminal (applicationId `dev.ferrux`).
Debug builds (`dev.ferrux.debug`) have no Linux environment and cannot use
`pkg`.

### First-Time Setup

```bash
pkg update && pkg upgrade
pkg install git-delta neovim tree htop wget jq
pkg install python python-pip openjdk-21 cmake ninja clang
pkg install eza bat fzf zoxide lazygit starship dust procs ripgrep fd
```

The termuxvoid channel adds `nodejs`, `golang`, `rust`, `emacs` and the
Python scientific stack:

```bash
pkg install nodejs golang rust emacs
pkg install python-numpy python-scipy matplotlib
```

### Verify

```bash
which git-delta nvim tree htop wget jq
which python pip java cmake ninja clang
which eza bat fzf zoxide lazygit starship dust procs rg fd
git-delta --version
nvim --version
python --version
java -version
cmake --version
ninja --version
```

### Common Development Workflows

#### Android NDK native builds

`cmake`, `ninja` and `clang` come from `pkg`; the Android SDK and NDK
themselves are host tools, not terminal packages.

```bash
cmake -B build \
      -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK_HOME/build/cmake/android.toolchain.cmake \
      -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-30 ../src
cmake --build build
```

#### Python scripting

```bash
pip install requests
python -c "import numpy; print(numpy.__version__)"
```

#### Cross-compilation

```bash
pkg install golang rust clang cmake ninja
go build -o myapp main.go
rustc main.rs -o myapp
```

### Troubleshooting

| Issue | Fix |
|-------|-----|
| `pkg: inaccessible or not found` | Use a release or emulator-test APK; debug builds have no bootstrap |
| `pkg install` fails | Run `pkg update && pkg upgrade` |
| command not found after install | Run `hash -r` or open a new session |
| package conflicts | `pkg remove <name>` then reinstall |
| checksum mismatch | Fix `TERMUX_PKG_SHA256`; `package-verify` catches stale pins weekly |
| build.sh fails | Check `bash -n`, `shellcheck`, and the required `TERMUX_PKG_*` fields |

### Development Workflow Best Practices

1. Run `pkg update && pkg upgrade` before installing new packages
2. Add new names to the matching `packages.txt`
3. Validate recipes with the rules `.github/workflows/package-lint.yml` uses
   (`TERMUX_PKG_*` fields, 64-hex SHA-256, `bash -n`, shellcheck)
4. Build and publish through the `FerraStack/ferrux-packages` CI
5. Test the package in the emulator job before release
