# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=tree
pkgver=1.9.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/auroraeosrose/tree/releases/download/1.9.0/tree-1.9.0.tar.gz"
)
hash=(
    "sha256:a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e"
)
build() {
    cd "${source_dir}"
    ./configure --prefix=/usr
    make
    make install
}
