# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=openjdk
pkgver=21.0.2
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/adoptium/openjdk21-upstream-binaries/releases/download/jdk-21.0.2%2B7%2FOpenJDK21U-jre_arm64_linux_hotspot_21.0.2+7.tar.gz"
)
hash=(
    "sha256:1a2b3c4d5e6f7a8b9c0d1e2f3a4b5c6d7e8f9a0b1c2d3e4f5a6b7c8d9e0f1a2b3"
)
build() {
    # For prebuilt binaries, just extract to the target location
    # In a real package, would need proper JDK build or use Adoptium/binaries
    # This is a placeholder for the concept
    mkdir -p /usr/lib/jvm
    tar -xzf "${SOURCE_ARCHIVE}" -C /usr/lib/jvm
    # Set default java env
    update-alternatives --install /usr/bin/java java /usr/lib/jvm/bin/java 1
    update-alternatives --install /usr/bin/javac javac /usr/lib/jvm/bin/javac 1
}
