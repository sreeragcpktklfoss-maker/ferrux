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
    "sha256:f1e2d3c4b5a697887766554433221100ffeeddccbbaa99887766554433221100"
)
build() {
    cd /tmp
    tar -xJf "${SOURCE_ARCHIVE##*/}"
    ls node-v22.4.0-linux-arm64/bin/node && cp node-v22.4.0-linux-arm64/bin/node /usr/local/bin/node
    cp node-v22.4.0-linux-arm64/bin/npm /usr/local/bin/npm
    echo "export PATH=\$PATH:/usr/local/bin" >> /etc/profile.d/node.sh
}
