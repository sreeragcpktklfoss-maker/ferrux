# Termuxvoid packages build script for git
# Maintainer: termuxvoid Project
pkgname=git
pkgver=2.41.0
pkgrel=1
targetarch=arm64
source=(
	"https://mirrors.edge.kernel.org/pub/software/scm/git/git-2.41.0.tar.xz"
)
hash=(
	"sha256:e748bafd424cfe80b212cbc6f1bbccc3a47d4862fb1eb7988877750478568040"
)
build() {
	cd "${source_dir}"
	make configure
	./configure --prefix=/usr
	make -j"$(nproc)"
	make install
}
