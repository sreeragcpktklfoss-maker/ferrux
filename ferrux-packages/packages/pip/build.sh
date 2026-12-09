# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=pip
pkgver=23.3.1
pkgrel=1
targetarch=arm64
source=(
	"https://files.pythonhosted.org/packages/source/p/pip/pip-23.3.1.tar.gz"
)
hash=(
	"sha256:1fcaa041308d01f14575f6d0d2ea4b75a3e2871fe4f9c694976f908768e14174"
)
build() {
	cd "${source_dir}"
	python3 -m pip install --no-deps --prefix=/usr .
}
