# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
# debugpy is a Python package. For ARM64, we build from source since
# PyPI only provides x86_64 manylinux wheels.
pkgname=debugpy
pkgver=1.8.22
pkgrel=1
targetarch=arm64
source=(
    "https://files.pythonhosted.org/packages/source/d/debugpy/debugpy-1.8.22.tar.gz"
)
hash=(
    "sha256:e489c7268e1c7b41e13b438d9c533d2a7af73fb59bf8cd30fead8286c1c39c4e"
)

build() {
    # Install Python build dependencies
    apt-get update && apt-get install -y \
        python3 \
        python3-pip \
        python3-setuptools \
        python3-wheel \
        python3-dev \
        build-essential

    cd "${source_dir}"
    
    # Build wheel for ARM64
    python3 -m pip wheel --no-deps -w /tmp/wheels .
    
    # Install the wheel
    python3 -m pip install --no-index --find-links=/tmp/wheels debugpy
    
    # Verify installation
    python3 -m debugpy --version
}
