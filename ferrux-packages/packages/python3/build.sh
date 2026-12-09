# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=python
pkgver=3.12.1
pkgrel=1
targetarch=arm64
source=(
    "https://www.python.org/ftp/python/3.12.1/Python-3.12.1.tar.gz"
)
hash=(
    "sha256:9b5c8e9a0d1f2a3b4c5d6e7f8a9b0c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8"
)
build() {
    cd "${source_dir}"
    ./configure --prefix=/usr --enable-loadable-sqlite-extensions
    make
    make install
}
