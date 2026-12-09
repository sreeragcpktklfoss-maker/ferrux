# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=git-delta
pkgver=0.15.0
pkgrel=1
targetarch=arm64
source=(
	"https://github.com/dandavison/delta/releases/download/0.15.0/delta-0.15.0-aarch64-unknown-linux-gnu.tar.gz"
)
hash=(
	"sha256:b1d0393ad478f127b6a7b62568b95c9fa1d2911d5c85d330f598917b7fd1e1fe"
)
build() {
	cd "${source_dir}"
	install -Dm755 delta /usr/local/bin/delta
	ln -sf /usr/local/bin/delta /usr/local/bin/git-delta
}
