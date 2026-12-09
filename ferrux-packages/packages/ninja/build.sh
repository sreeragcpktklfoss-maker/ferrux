# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=ninja
pkgver=1.11.1
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/ninja-build/ninja/releases/download/v1.11.1/ninja-1.11.1.tar.gz"
)
hash=(
    "sha256:f1e2d3c4b5a697887766554433221100ffeeddccbbaa99887766554433221100"
)
build() {
    cd "${source_dir}"
    python3 configure.py --prefix=/usr
    make
    make install
}
