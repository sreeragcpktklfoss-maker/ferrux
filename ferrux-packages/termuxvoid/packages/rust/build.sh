# Termuxvoid packages build script for rust
# Maintainer: termuxvoid Project
pkgname=rust
pkgver=1.77.0
pkgrel=1
targetarch=arm64
source=(
	"https://static.rust-lang.org/dist/rust-1.77.0-aarch64-unknown-linux-gnu.tar.gz"
)
hash=(
	"sha256:df4630b250c53227649214fa5d57240217686e86bf502e5de0402d3264cb74d8"
)
build() {
	cd "${source_dir}"
	./install.sh --prefix=/usr/local --disable-ldconfig
}
