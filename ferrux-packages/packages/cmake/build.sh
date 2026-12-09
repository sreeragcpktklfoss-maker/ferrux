# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=cmake
pkgver=3.29.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/Kitware/CMake/releases/download/v3.29.0/cmake-3.29.0.tar.gz"
)
hash=(
    "sha256:a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e"
)
build() {
    cd "${source_dir}"
    ./bootstrap --prefix=/usr
    make
    make install
}
