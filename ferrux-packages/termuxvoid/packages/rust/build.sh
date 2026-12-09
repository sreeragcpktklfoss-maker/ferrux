# Termuxvoid packages build script for rust
# Maintainer: termuxvoid Project
pkgname=rust
pkgver=1.77.0
pkgrel=1
targetarch=arm64
source=(
    "https://static.rust-lang.org/dist/rust-1.77.0-arm64-unknown-linux-gnu.tar.gz"
)
hash=(
    "sha256:a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e"
)
build() {
    cd /tmp
    tar -xzf "${SOURCE_ARCHIVE##*/}"
    ls rust/bin/rustc && cp rust/bin/rustc /usr/local/bin/rustc
    cp rust/bin/cargo /usr/local/bin/cargo
    echo "export PATH=\$PATH:/usr/local/bin" >> /etc/profile.d/rust.sh
}
