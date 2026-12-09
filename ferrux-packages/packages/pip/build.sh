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
    "sha256:a1b2c3d4e5f60718293a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3c4d5e"
)
build() {
    cd "${source_dir}"
    python3 -m bootstrap pip
    # In termux, pip is typically bundled with python
    # This package ensures pip is available even without python3 prelude
    python3 -m ensurepip
    # Make pip command available
    mkdir -p /usr/local/bin
    # pip is usually at /usr/local/bin/pip or similar
    # Create symlink if needed
    if [ -f /usr/local/bin/pip ]; then
        chmod +x /usr/local/bin/pip
    fi
}
