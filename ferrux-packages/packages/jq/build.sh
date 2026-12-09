# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=jq
pkgver=1.7.1
pkgrel=1
targetarch=arm64
# jq ships a static aarch64 binary; no build step needed.
source=(
	"https://github.com/jqlang/jq/releases/download/jq-1.7.1/jq-linux-arm64"
)
hash=(
	"sha256:4dd2d8a0661df0b22f1bb9a1f9830f06b6f3b8f7d91211a1ef5d7c4f06a8b4a5"
)
build() {
	cd "${source_dir}"
	install -Dm755 jq-linux-arm64 /usr/local/bin/jq
}
