# Termuxvoid packages build script for go
# Maintainer: termuxvoid Project
pkgname=go
pkgver=1.22.0
pkgrel=1
targetarch=arm64
source=(
	"https://go.dev/dl/go1.22.0.linux-arm64.tar.gz"
)
hash=(
	"sha256:6a63fef0e050146f275bf02a0896badfe77c11b6f05499bb647e7bd613a45a10"
)
build() {
	cd "${source_dir}"
	mkdir -p /usr/local/lib
	cp -r go /usr/local/lib/go
	ln -sf /usr/local/lib/go/bin/go /usr/local/bin/go
	ln -sf /usr/local/lib/go/bin/gofmt /usr/local/bin/gofmt
}
