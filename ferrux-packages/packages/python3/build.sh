# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=python3
pkgver=3.12.1
pkgrel=1
targetarch=arm64
source=(
	"https://www.python.org/ftp/python/3.12.1/Python-3.12.1.tgz"
)
hash=(
	"sha256:d01ec6a33bc10009b09c17da95cc2759af5a580a7316b3a446eb4190e13f97b2"
)
build() {
	cd "${source_dir}"
	./configure --prefix=/usr --with-ensurepip=install
	make -j"$(nproc)"
	make install
}
