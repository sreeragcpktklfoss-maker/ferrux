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
	"sha256:fa2dc35bab5184ecbc46a9ef83def2aaaa3f4c9f3c97d4bd19dcb07d4da637de"
)
build() {
	cd "${source_dir}"
	./configure --prefix=/usr --with-ssl=openssl
	make -j"$(nproc)"
	make install
}
