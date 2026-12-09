# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=tree
pkgver=2.3.2
pkgrel=1
targetarch=arm64
source=(
	"https://github.com/Old-Man-Programmer/tree/archive/refs/tags/2.3.2.tar.gz"
)
hash=(
	"sha256:22cf32e84e3eb508d97a9e991c2c3cc006b9dcf4afed201d96311c5c57d08fcf"
)
build() {
	cd "${source_dir}"
	make -j"$(nproc)"
	make install PREFIX=/usr
}
