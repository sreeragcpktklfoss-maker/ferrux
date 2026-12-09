# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=make
pkgver=4.4.1
pkgrel=1
targetarch=arm64
source=(
	"https://ftp.gnu.org/gnu/make/make-4.4.1.tar.gz"
)
hash=(
	"sha256:dd16fb1d67bfab79a72f5e8390735c49e3e8e70b4945a15ab1f81ddb78658fb3"
)
build() {
	cd "${source_dir}"
	./configure --prefix=/usr
	make -j"$(nproc)"
	make install
}
