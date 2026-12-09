# Termuxvoid packages build script for git
# Maintainer: termuxvoid Project
pkgname=git
pkgver=2.41.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/git/git/v2.41.0.tar.gz"
)
hash=(
    "sha256:4b82b79e6c8f7a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4"
)
build() {
    cd "${source_dir}"
    ./configure --prefix=/usr
    make
    make install
}
