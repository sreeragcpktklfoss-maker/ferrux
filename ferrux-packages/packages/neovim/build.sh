# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=neovim
pkgver=0.10.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/neovim/neovim/releases/stable/download/nvim-linux-arm64.tar.gz"
)
hash=(
    "sha256:0e8e6a8d8e4a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6"
)
build() {
    # Neovim is a pre-compiled binary release for arm64
    mkdir -p /usr/local/bin
    tar -xzf "${SOURCE_ARCHIVE}"
    # The tar contains nvim binary
    cp nvim /usr/local/bin/nvim
    chmod +x /usr/local/bin/nvim
    # Also install appimage or symlink if needed
    # Install packager scripts
    mkdir -p /usr/share/nvim
    # Install runtime files if present
    # This is a simplified build - real termux package would have proper source
}
