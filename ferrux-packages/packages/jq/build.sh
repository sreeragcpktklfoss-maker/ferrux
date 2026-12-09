# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=jq
pkgver=1.7.1
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-1.7.1.tar.gz"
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
