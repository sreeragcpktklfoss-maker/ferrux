# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=htop
pkgver=3.2.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/htop-dev/htop/releases/download/3.2.0/htop-3.2.0.tar.gz"
)
hash=(
    "sha256:0e8e6a8d8e4a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6"
)
build() {
    cd "${source_dir}"
    ./configure --prefix=/usr
    make
    make install
}
