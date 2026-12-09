# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=wget
pkgver=1.24.5
pkgrel=1
targetarch=arm64
source=(
    "https://ftp.gnu.org/gnu/wget/wget-1.24.5.tar.gz"
)
hash=(
    "sha256:4b82b79e6c8f7a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4"
)
build() {
    cd "${source_dir}"
    ./configure --prefix=/usr --with-ssl=openssl
    make
    make install
}
