# Termuxvoid packages build script for neovim
# Maintainer: termuxvoid Project
pkgname=neovim
pkgver=0.10.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/neovim/neovim/releases/tag/v0.10.0"
)
hash=(
    "sha256:a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e"
)
build() {
    # Neovim binary release arm64
    mkdir -p /usr/local/bin
    cd /tmp
    tar -xzf "${SOURCE_ARCHIVE##*/}"
    ls /tmp/nvim-linux-arm64/bin/nvim && cp /tmp/nvim-linux-arm64/bin/nvim /usr/local/bin/nvim
    chmod +x /usr/local/bin/nvim
    mkdir -p /usr/local/share/nvim
    ls /tmp/nvim-linux-arm64/share/nvim/runtime && cp -r /tmp/nvim-linux-arm64/share/nruntime /usr/local/share/nvim/
}
