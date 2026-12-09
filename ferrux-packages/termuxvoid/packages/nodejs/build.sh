# Termuxvoid packages build script for nodejs
# Maintainer: termuxvoid Project
pkgname=nodejs
pkgver=22.4.0
pkgrel=1
targetarch=arm64
source=(
	"https://nodejs.org/dist/v22.4.0/node-v22.4.0-linux-arm64.tar.xz"
)
hash=(
	"sha256:ae2a05ed0a7de095ddf6b2ee4fa4cfe935754ecdd4d115fde57edbc54818b93e"
)
build() {
	cd "${source_dir}"
	mkdir -p /usr/local/lib/nodejs
	cp -r node-v22.4.0-linux-arm64 /usr/local/lib/nodejs/
	ln -sf /usr/local/lib/nodejs/node-v22.4.0-linux-arm64/bin/node /usr/local/bin/node
	ln -sf /usr/local/lib/nodejs/node-v22.4.0-linux-arm64/bin/npm /usr/local/bin/npm
	ln -sf /usr/local/lib/nodejs/node-v22.4.0-linux-arm64/bin/npx /usr/local/bin/npx
}
