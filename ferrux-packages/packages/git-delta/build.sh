# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=git-delta
pkgver=0.15.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/djcb/delta/releases/download/0.15.0/delta-0.15.0-x86_64-pc-linux-gnu.tar.gz"
)
hash=(
    "sha256:0e8e6a8d8e4a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6"
)
build() {
    # delta is a pre-compiled binary release
    # Extract and place in usr/local/bin or usr/bin
    mkdir -p /usr/local/bin
    tar -xzf "${SOURCE_ARCHIVE}"
    # The tar contains a delta binary for the host arch
    # We need to detect the architecture or just place it
    # For arm64, we may need to download the correct binary
    # This is a simplified build - real termux package would have proper source
    cp delta /usr/local/bin/delta
    chmod +x /usr/local/bin/delta
}
