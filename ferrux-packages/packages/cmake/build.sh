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
	"sha256:a0669630aae7baa4a8228048bf30b622f9e9fd8ee8cedb941754e9e38686c778"
)
build() {
	cd "${source_dir}"
	./bootstrap --prefix=/usr --parallel="$(nproc)"
	make -j"$(nproc)"
	make install
}
