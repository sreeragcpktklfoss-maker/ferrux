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
    "sha256:1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3"
)
build() {
    cd /tmp
    tar -xzf "${SOURCE_ARCHIVE##*/}"
    ls go/bin/go && cp go/bin/go /usr/local/bin/go
    cp go/bin/gofmt /usr/local/bin/gofmt
    # Set GOROOT and PATH
    mkdir -p /usr/local/go
    cp -r go /usr/local/go/
    echo "export PATH=\$PATH:/usr/local/bin:/usr/local/go/bin" >> /etc/profile.d/go.sh
}
