# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=htop
pkgver=3.2.0
pkgrel=1
targetarch=arm64
source=(
	"https://github.com/htop-dev/htop/releases/download/3.2.0/htop-3.2.0.tar.xz"
)
hash=(
	"sha256:e0f645d4ac324f2c4c48aaa7a3a96d007b95516559550be0b56e423fc5b6d783"
)
build() {
	cd "${source_dir}"
	./configure --prefix=/usr
	make -j"$(nproc)"
	make install
}
