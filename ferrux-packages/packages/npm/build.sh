# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=npm
pkgver=10.8.1
pkgrel=1
targetarch=arm64
# npm is bundled with Node.js - we extract it from Node.js distribution
source=(
    "https://nodejs.org/dist/v22.4.0/node-v22.4.0-linux-arm64.tar.xz"
)
hash=(
    "sha256:ae2a05ed0a7de095ddf6b2ee4fa4cfe935754ecdd4d115fde57edbc54818b93e"
)
build() {
    cd "${source_dir}"
    # Node.js distribution includes npm and npx
    cp bin/npm /usr/local/bin/npm
    cp bin/npx /usr/local/bin/npx
    chmod +x /usr/local/bin/npm /usr/local/bin/npx
    # Node.js binary itself
    cp bin/node /usr/local/bin/node
    chmod +x /usr/local/bin/node
    # Create symlinks for common node tools
    ln -sf /usr/local/bin/node /usr/local/bin/nodejs 2>/dev/null || true
}
