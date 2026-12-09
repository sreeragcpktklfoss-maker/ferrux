# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
# Note: gfortran is part of GCC. Building GCC from source takes ~2-4 hours.
# This script builds GCC with Fortran support enabled.
pkgname=gfortran
pkgver=11.3.0
pkgrel=1
targetarch=arm64
source=(
    "https://ftp.gnu.org/gnu/gcc/gcc-11.3.0/gcc-11.3.0.tar.gz"
)
hash=(
    "sha256:98438e6cc7294298b474cf0da7655d9a8c8b796421bb0210531c294a950374ed"
)

build() {
    # Install dependencies for building GCC
    apt-get update && apt-get install -y \
        build-essential \
        libgmp-dev \
        libmpfr-dev \
        libmpc-dev \
        libisl-dev \
        zlib1g-dev \
        flex \
        bison \
        texinfo \
        libncurses5-dev \
        libstdc++-12-dev

    cd "${source_dir}"
    
    # Download prerequisites
    ./contrib/download_prerequisites
    
    # Configure GCC with Fortran support
    mkdir -p build-gcc && cd build-gcc
    ../configure \
        --prefix=/usr \
        --enable-languages=c,c++,fortran \
        --disable-multilib \
        --disable-bootstrap \
        --with-system-zlib \
        --enable-threads=posix \
        --enable-__cxa_atexit \
        --enable-clocale=gnu \
        --enable-libstdcxx-debug \
        --enable-libstdcxx-time=yes \
        --with-default-libstdcxx-abi=new \
        --enable-gnu-unique-object \
        --disable-libquadmath \
        --disable-libquadmath-support \
        --enable-plugin \
        --enable-gold \
        --enable-ld=default \
        --with-plugin-ld=ld.gold \
        --enable-linker-build-id \
        --with-arch=armv8-a \
        --with-tune=cortex-a53 \
        --with-fpu=neon

    # Build (this takes a long time - use -j$(nproc) for parallel build)
    make -j$(nproc)
    
    # Install
    make install
    
    # Verify gfortran installation
    gfortran --version
}
