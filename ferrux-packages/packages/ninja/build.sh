# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=ninja
pkgver=1.11.1
pkgrel=1
targetarch=arm64
source=(
	"https://github.com/ninja-build/ninja/archive/refs/tags/v1.11.1.tar.gz"
)
hash=(
	"sha256:31747ae633213f1eda3842686f83c2aa1412e0f5691d1c14dbbcc67fe7400cea"
)
build() {
	cd "${source_dir}"
	python3 configure.py --bootstrap
	install -Dm755 ninja /usr/local/bin/ninja
}
