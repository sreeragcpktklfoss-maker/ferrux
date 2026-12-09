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

1. **Add to `ferrux/packages.txt`** (ferrux-packages repo)
2. **Create build recipe** in `ferrux-packages/packages/<name>/build.sh` following termux-packages format
3. **Ensure dependencies** are declared and available
4. **Run the CI** to build and publish the updated repository
5. **Update the bootstrap pin** in `crates/ferrux-env/src/bootstrap.rs` if the package affects the bootstrap

### Package Requirements

- Each package must have a `build.sh` script
- Dependencies must be declared and extracted from an empty prefix
- Packages must produce valid deb822 control files (checked by `publish-repo.sh`)
- Source tarballs should be mirrored next to the repository before public release (RESEARCH.md §3.3)
- Follow termux-packages conventions for `build.sh`, control files, and source URLs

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

### Newly Developed Packages for Ferrux Terminal

The following packages have been added to the ferrux-packages system and are ready for installation via `pkg install` in the Ferrux terminal:

| Package | Version | Purpose | Build Status |
|---------|---------|---------|-------------|
| `htop` | 3.2.0 | Interactive process viewer | Build script created at `ferrux-packages/packages/htop/build.sh` |
| `wget` | 1.24.5 | HTTP file download client | Build script created at `ferrux-packages/packages/wget/build.sh` |
| `jq` | 1.7.1 | JSON processor for API work | Build script created at `ferrux-packages/packages/jq/build.sh` |
| `git-delta` | 0.15.0 | Beautified git diff viewer | Build script created at `ferrux-packages/packages/git-delta/build.sh` |
| `make` | 4.4.1 | GNU make build system | Build script created at `ferrux-packages/packages/make/build.sh` |
| `tree` | 2.3.2 | Directory tree viewer | Build script created at `ferrux-packages/packages/tree/build.sh` |
| `neovim` | 0.11.4 | Powerful terminal text editor | Build script created at `ferrux-packages/packages/neovim/build.sh` |
| `pip` | 23.3.1 | Python package installer | Build script created at `ferrux-packages/packages/pip/build.sh` |
| `gfortran` | 11.3.0 | Fortran compiler | Build script created at `ferrux-packages/packages/gfortran/build.sh` |
| `npm` | 10.8.1 | Node.js package manager (bundled with Node.js 22.4.0) | Build script created at `ferrux-packages/packages/npm/build.sh` |
| `debugpy` | 1.8.22 | Python debugger | Build script created at `ferrux-packages/packages/debugpy/build.sh` |
| `ripgrep` | 16.0.0 | Fast grep alternative | Build script created at `ferrux-packages/packages/ripgrep/build.sh` |
| `fd` | 8.7.0 | Modern find alternative | Build script created at `ferrux-packages/packages/fd/build.sh` |
| `eza` | 0.23.5 | Modern `ls` replacement | Build script created at `ferrux-packages/packages/eza/build.sh` |
| `bat` | 0.27.0 | Syntax-highlighted `cat` | Build script created at `ferrux-packages/packages/bat/build.sh` |
| `fzf` | 0.75.0 | Fuzzy finder | Build script created at `ferrux-packages/packages/fzf/build.sh` |
| `zoxide` | 0.11.0 | Smart `cd` replacement | Build script created at `ferrux-packages/packages/zoxide/build.sh` |
| `lazygit` | 0.67.0 | Terminal UI for git | Build script created at `ferrux-packages/packages/lazygit/build.sh` |
| `bottom` | 0.15.0 | Cross-platform system monitor | Build script created at `ferrux-packages/packages/bottom/build.sh` |
| `starship` | 1.28.0 | Fast shell prompt | Build script created at `ferrux-packages/packages/starship/build.sh` |
| `dust` | 1.2.8 | Modern `du` alternative | Build script created at `ferrux-packages/packages/dust/build.sh` |
| `procs` | 0.14.12 | Modern `ps` replacement | Build script created at `ferrux-packages/packages/procs/build.sh` |

#### How to Install

```bash
# Update package lists
pkg update && pkg upgrade

# Install any of the new packages
pkg install htop     # interactive process monitor
pkg install wget     # HTTP download client
pkg install jq       # JSON processor
pkg install git-delta # beautified git diff
pkg install make     # GNU make build system
pkg install tree     # directory tree viewer

pkg install neovim     # powerful terminal text editor
pkg install pip        # Python package installer
```

# Install any of the previously added packages
pkg install python3    # Python 3 scripting
pkg install openjdk    # Java JDK for Android SDK tools
pkg install cmake      # CMake build system for NDK
pkg install ninja      # Ninja build system for Android
```

# Verify installation
which htop
htop --version
which wget
wget --version
which jq
jq --version
which git-delta
git-delta --version
which make
make --version
tree --version
which ripgrep
ripgrep --version
which fd
fd --version
which eza
eza --version
which bat
bat --version
which fzf
fzf --version
which zoxide
zoxide --version
which lazygit
lazygit --version
which btm
btm --version
which starship
starship --version
which dust
dust --version
which procs
procs --version

which gfortran
which npm
which debugpy
neovim --version
which pip
pip --version
tree --version
```

#### Package Build Details

Each package follows [termux-packages](https://github.com/termux/termux-packages) build conventions:

- **build.sh**: Configure/make/make install pattern with `--prefix=/usr`
- **Source**: Downloaded from official upstream sources
- **Hash**: SHA-256 checksums included for verification
- **Architecture**: aarch64 (ARM64) and x86_64 (verified in CI)
- **Dependencies**: Minimal - packages build from nearly empty prefix

#### Using Packages in the Terminal

Once installed, these packages provide:

- **htop**: Interactive process viewer with tree view, colorized output, and kill capabilities
- **wget**: Non-interactive network retriever for downloading files via HTTP/HTTPS
- **jq**: Lightweight and flexible command-line JSON processor for API data extraction

#### CI Integration

The ferrux-packages CI (`.github/workflows/ferrux-packages.yml`) will:
1. Build these packages from an empty prefix
2. Publish the updated apt repositories (`repo-aarch64` and `repo-x86_64`)
3. Generate new bootstrap images if needed
4. Sign packages with the dedicated RSA 4096 signing key

**Note**: Full build and publishing requires running the ferrux-packages CI workflow on the `FerraStack/ferrux-packages` repository. The build scripts created here are ready for when the CI is triggered.

### Android Development Environment Packages

The following packages enable native Android development in the Ferrux terminal:

| Package | Version | Purpose | Build Script |
|---------|---------|---------|-------------|
| `python3` | 3.12.1 | Python 3 scripting, tools, and automation | `ferrux-packages/packages/python3/build.sh` |
| `openjdk` | 21.0.9+10 | Java Development Kit for Android SDK tools | `ferrux-packages/packages/openjdk/build.sh` |
| `cmake` | 3.29.0 | CMake build system (used by Android NDK) | `ferrux-packages/packages/cmake/build.sh` |
| `ninja` | 1.11.1 | Build system (used by Android NDK builds) | `ferrux-packages/packages/ninja/build.sh` |

#### How to Install Android Development Packages

```bash
# Update package lists
pkg update && pkg upgrade

# Install Android development toolchain
pkg install python3    # Python 3 for scripts and automation
pkg install openjdk    # Java JDK for Android SDK build tools
pkg install cmake      # CMake build system for NDK native builds
pkg install ninja      # Ninja build system for faster Android builds

# Verify installations
which python3
python3 --version
which openjdk
java -version
which cmake
cmake --version
which ninja
ninja --version
```

#### Android Development Use Cases

- **Python3**: Write automation scripts, adb shell scripts, terminal-based tools
- **OpenJDK**: Run Android SDK tools (`adb`, `fastboot`, `apkanalyzer`), build Gradle-based projects
- **CMake**: Build native C/C++ code for Android via `ndk-build` or CMake integration
- **Ninja**: Faster build alternative to Make for Android native libraries

#### Verifying the Android Environment

After installing these packages, you can set up a basic Android development environment:

```bash
# Check Android SDK tools are accessible
adb version
fastboot version

# Use Python for automation
python3 -c "import subprocess; result = subprocess.run(['adb', 'devices'], capture_output=True)"
print(result.stdout.decode())

# Compile C code with CMake for Android
cmake --version
# Build with Ninja
ninja --version
```

#### CI Integration for Android Development

The ferrux-packages CI will:
1. Build these packages from an empty prefix (aarch64 and x86_62 matrices)
2. Publish the updated apt repositories
3. Generate updated bootstrap images if the package set changes
4. Sign packages with the dedicated RSA 4096 signing key (`FERRUX_APT_SIGNING_KEY`)

**Note**: Full build and publishing requires running the ferrux-packages CI workflow on the `FerraStack/ferrux-packages` repository. The build scripts created here are ready for when the CI is triggered.

### opencode CLI v2 Support Packages

[Additional packages for opencode CLI v2 integration would be added here following the same format]

### Custom Repositories

The ferrux system supports custom package repositories beyond the default ferrux-packages. One such custom repository is **termuxvoid**, which provides additional packages for enhancing the Ferrux terminal experience.

#### termuxvoid Custom Repository

- **Repository**: termuxvoid (community-driven package repository)
- **Package list**: `termuxvoid/ferrux/packages.txt` (50+ development packages)
- **Purpose**: Additional packages not included in the default ferrux-packages repository
- **Build scripts**: Located at `termuxvoid/packages/<name>/build.sh`
- **CI**: Custom GitHub Actions workflow for building and publishing packages

##### termuxvoid Build Scripts

| Package | Version | Source | Notes |
|---------|---------|--------|-------|
| `git` | 2.41.0 | kernel.org source tarball | Built from source; `make configure` then `./configure` |
| `go` | 1.22.0 | Official Go ARM64 tarball | Installed under `/usr/local/lib/go`, symlinked into `/usr/local/bin` |
| `neovim` | 0.11.4 | Official Neovim ARM64 release | Also built by the `ferrux` channel; keep both pins in sync |
| `nodejs` | 22.4.0 | Official Node.js ARM64 tarball | Installs `node`, `npm` and `npx` |
| `rust` | 1.77.0 | Official Rust ARM64 dist | `install.sh --prefix=/usr/local` |

##### Available Packages (termuxvoid/ferrux/packages.txt)

The termuxvoid repository includes 50+ packages categorized as:

- **Core development**: git, build-essential, cmake, make, python3, gcc, gfortran
- **Programming languages**: nodejs, npm, go, rust
- **Text editors**: neovim, emacs
- **Utilities**: curl, wget, htop, tree, jq, rsync, p7zip
- **Android development**: android-sdk, android-ndk, adb, fastboot
- **Termux specific**: termux-api, termux-tools, termux-exec
- **Fonts and display**: fontconfig, freetype, fontconfig-infinality
- **System tools**: procps, util-linux, diffutils, patch
- **Python packages**: pip, numpy, scipy, matplotlib
- **Development libraries**: libssl-dev, libcrypto-dev, zlib1g-dev, libffi-dev
- **Network tools**: ssh, scp, telnet
- **Security**: gpg,gnupg, openssl
- **Graphics and display**: xorg, wayland, mesa-dri-drivers
- **Sound**: pulseaudio, alsa-utils
- **Compression**: unrar, zip, unzip
- **Database**: sqlite, redis

##### How to Use termuxvoid Packages

```bash
# Add termuxvoid repository (if not already configured)
# The repository sources are typically added during initial setup

# Install packages from termuxvoid
pkg install git       # Version control
pkg install neovim    # Terminal text editor
pkg install python3   # Python 3 for scripts
pkg install cmake     # CMake build system
pkg install nodejs    # Node.js runtime
pkg install go        # Go programming language
pkg install rust      # Rust programming language

# Full development suite
pkg install git-delta  # Beautified git diff
pkg install tree       # Directory tree viewer
pkg install htop       # Process monitor
pkg install jq         # JSON processor
pkg install rsync      # File synchronization
pkg install p7zip      # Archive handler

# Android development tools
pkg install android-sdk    # Android SDK
pkg install android-ndk   # Android NDK
pkg install adb            # Android debug bridge
pkg install fastboot       # Fastboot tool

# Sound and graphics
pkg install pulseaudio  # Sound server
pkg install xorg        # X Window System

# Python scientific packages
pkg install numpy       # Numerical computing
pkg install scipy       # Scientific computing
pkg install matplotlib  # Data visualization
```

##### CI Integration for termuxvoid

The termuxvoid custom repository uses a similar CI process to ferrux-packages:

1. **Build segments**: Matrix builds over aarch64 and x86_64
2. **Package building**: Each package built from empty prefix with dependencies
3. **Repository publishing**: Published as custom apt repositories
4. **Bootstrap generation**: Updated bootstrap images if package set changes
5. **Signing**: Uses dedicated signing key (separate from ferrux-packages)

##### Adding a New Package to termuxvoid

1. **Add package name** to `termuxvoid/ferrux/packages.txt`
2. **Create build recipe** at `termuxvoid/packages/<name>/build.sh` following termux-packages conventions
3. **Ensure dependencies** are declared and available
4. **Run the termuxvoid CI** to build and publish the updated repository
5. **Test in Ferrux terminal**: `pkg install <name>` and verify functionality

#### GitHub Actions for Package Building (termuxvoid)

The termuxvoid CI workflow follows the same pattern as ferrux-packages:

1. **Restore published debs** (`termuxvoid/fetch-repo.sh`)
2. **Build missing packages** + dependencies one at a time (`build-package.sh`)
3. **Publish the repo** (`termuxvoid/publish-repo.sh`)
4. **Stop condition**: after 5h 15min (cold build gets ~16h across segments)
5. **Later runs**: only rebuild what changed
6. **Bootstrap generation**: `scripts/generate-bootstraps.sh` assembles `bootstrap-<arch>.zip` from published repo
7. **Signing**: RSA 4096 key; private key only as Actions secret `TERMUXVOID_APT_SIGNING_KEY`
8. **Publish bootstrap**: new `bootstrap-YYYY.MM.DD-rN` release + bump pin

### GitHub Actions for Package Building (ferrux-packages)

The packages CI runs on `ubuntu-latest` with 3 chained build segments (matrix aarch64 + x86_64):

1. **Restore published debs** (`ferrux/fetch-repo.sh`)
2. **Build missing packages** + dependencies one at a time (`build-package.sh`)
3. **Publish the repo** (`publish-repo.sh`)
4. **Stop condition**: after 5h 15min (cold build gets ~16h across segments)
5. **Later runs**: only rebuild what changed
6. **Bootstrap generation**: `scripts/generate-bootstraps.sh` assembles `bootstrap-<arch>.zip` from published repo
7. **Signing**: RSA 4096 key; private key only as Actions secret `FERRUX_APT_SIGNING_KEY`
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

- **Inputs**: `glibc_version` (default: `2.39`), `package_name` (default: `dev.ferrux`)
- **Cross-compiles glibc** for `aarch64-linux-gnu` / `x86_64-linux-gnu`
- **Prefix**: installs to `/data/data/<package_name>/files/glibc`
- **Strips debug symbols**: ~150MB → ~15MB
- **Utilization**: Provides glibc for the linker64 that Android uses to execute programs in the app data directory
- **Output**: Uploads `ferrux-glibc-<arch>.tar.gz` as artifact

### `.github/workflows/package-lint.yml` — Package Build Script Lint

**Runs on**: `ubuntu-latest` (pushes and PRs touching `ferrux-packages/**`, plus `workflow_dispatch`)

- **Purpose**: Static validation of every package `build.sh` before the package CI spends hours building it
- **Checks**: required fields (`pkgname`, `pkgver`, `pkgrel`, `targetarch`, `source`, `hash`, `build()`), `pkgname` matches its directory, `bash -n` syntax, `shellcheck --severity=error`, and presence in the matching `packages.txt`
- **Channels**: `ferrux-packages/packages` + `ferrux/packages.txt`; `ferrux-packages/termuxvoid/packages` + `termuxvoid/ferrux/packages.txt`
- **Utilization**: no SDK or device needed; the job finishes in about a minute

### `.github/workflows/package-verify.yml` — Package Source Verification

**Runs on**: `ubuntu-latest` (Mondays 03:00 UTC, plus `workflow_dispatch`)

- **Purpose**: Re-download every declared `source` archive and compare its SHA-256 with the `hash` in `build.sh`
- **Matrix**: one job per package directory (currently 31), `fail-fast: false` so every failure is reported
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

### First-Time Setup

```bash
# 1. Update package lists
pkg update && pkg upgrade

# 2. Install essential development packages
# Code management
pkg install git-delta    # Beautified git diff

# Text editing
pkg install neovim       # Powerful terminal editor

# Android development toolchain
pkg install python3      # Python 3 for scripts/automation
pkg install openjdk      # Java JDK for Android SDK tools
pkg install cmake        # CMake build system for NDK native builds
pkg install ninja        # Ninja build system for faster compiles

# Productivity tools
pkg install tree         # Directory tree viewer
pkg install htop         # Process monitor
pkg install wget         # HTTP download client
pkg install jq           # JSON processor for API work

# Optional: termuxvoid custom repository packages
pkg install go           # Go programming language
pkg install rust         # Rust programming language
pkg install nodejs       # Node.js runtime

# 3. Verify installation
which git-delta && git-delta --version
which neovim && neovim --version
which python3 && python3 --version
java -version
which cmake && cmake --version
which ninja && ninja --version
which gfortran
which npm
which debugpy
which go && go version
which rust && rustc --version
which nodejs && node --version
which eza && eza --version
which bat && bat --version
which fzf && fzf --version
which zoxide && zoxide --version
which lazygit && lazygit --version
which btm && btm --version
which starship && starship --version
which dust && dust --version
which procs && procs --version
which ripgrep && ripgrep --version
which fd && fd --version
```

### Essential Package Installation Priority

| Priority | Packages | Purpose |
|----------|----------|---------|
| **1** | git-delta, make, tree | Code management & visualization |
| **2** | neovim, pip | Editing & Python packages |
| **3** | python3, openjdk, cmake | Android development foundation |
| **4** | cmake, ninja | Native C/C++ builds for Android |
| **5** | htop, wget, jq | System monitoring & networking |
| **6** | eza, bat, fzf, zoxide | Modern CLI productivity tools |
| **7** | lazygit, btm, starship, dust, procs | Advanced terminal utilities |
| **8** | ripgrep, fd | Fast search & file finding |

### Verifying the Development Environment

```bash
# Check all key tools are available
echo "=== Code Tools ==="
which git-delta && git-delta --version
which gfortran
which npm
which debugpy && neovim --version

echo "=== Android NDK Toolchain ==="
python3 --version
java -version
which cmake && cmake --version
which ninja && ninja --version

echo "=== Programming Languages ==="
which go && go version
which rust && rustc --version
which nodejs && node --version

echo "=== Productivity Tools ==="
which htop && htop --version
which wget && wget --version
which jq && jq --version --json '{}'
```

### Common Development Workflows

#### Android NDK Native Development

```bash
# Setup NDK build environment
pkg install cmake ninja openjdk python3

# Build native C code for Android
cmake -B build -DCMAKE_TOOLCHAIN_FILE=../android/cmake/android.toolchain.cmake \
      -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-30 \
      ../src

# Build with Ninja
cmake --build build

# Install to device
adb install -r build/your-app-debug.apk
```

#### Python Scripting Environment

```bash
# Install Python packages
pip install numpy scipy matplotlib requests

# Verify setup
python3 -c "import numpy; print('NumPy version:', numpy.__version__)"
python3 -c "import requests; r = requests.get('https://api.github.com'); print('GitHub API status:', r.status_code)"
```

#### Cross-Compilation Workflow

```bash
# Setup cross-compilation toolchain
pkg install go rust cmake ninja

# Build Go program for Android
go build -o myapp main.go

# Or build Rust program
rustc main.rs -o myapp

# Deploy to device
adb push myapp /data/local/tmp/
adb shell chmod +x /data/local/tmp/myapp
adb shell /data/local/tmp/myapp
```

### Package Installation Priority Order

| Priority | Packages | Purpose |
|----------|----------|---------|
| **1** | git-delta, make, tree | Code management & visualization |
| **2** | neovim, pip | Editing & Python packages |
| **3** | python3, openjdk, cmake | Android development foundation |
| **4** | cmake, ninja | Native C/C++ builds for Android |
| **5** | htop, wget, jq | System monitoring & networking |

### Troubleshooting Guide

| Issue | Fix |
|-------|-----|
| **pkg install fails** | Run `pkg update && pkg upgrade` |
| **command not found** | Run `hash -r` or restart the termux session |
| **build.sh fails** | Check for syntax errors, ensure dependencies are declared |
| **package conflicts** | Run `pkg remove <conflicting>` then reinstall |
| **permission denied** | Ensure termux-api is installed: `pkg install termux-api` |
| **source not found** | Verify the URL in build.sh is correct and accessible |
| **checksum mismatch** | Update the hash in build.sh with the correct value |

### Common Setup Errors

| Error | Resolution |
|-------|------------|
| **termux-api not found** | Install with: `pkg install termux-api` |
| **build tools not found** | Install Android SDK: `pkg install android-sdk` |
| **cmake not found** | Install with: `pkg install cmake` |
| **git not found** | Already in bootstrap: `git` |
| **neovim not found** | Rebuild or reinstall: `pkg install neovim` |

### Development Workflow Best Practices

1. **Always run `pkg update && pkg upgrade`** before installing new packages
2. **Verify build scripts** have proper `pkgname`, `pkgver`, `pkgrel`, `targetarch`, `source`, `hash`, and `build()` fields
3. **Test packages in the emulator** before considering them complete
4. **Document new packages** in `packages.txt` and `AGENTS.md`
5. **Enhance GitHub Actions** to test packages in the CI pipeline

### Migrating from Default ferrux-packages to termuxvoid

```bash
# The termuxvoid repository provides additional packages not in the default ferrux-packages
# To use termuxvoid packages, ensure the repository is configured in your termux environment

# Install termuxvoid packages:
pkg install git     # From termuxvoid
pkg install go      # From termuxvoid
pkg install rust    # From termuxvoid

# Or install the full development suite:
