# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
# Temurin JRE for aarch64; requires the Ferrux glibc runtime.
pkgname=openjdk
pkgver=21.0.9+10
pkgrel=1
targetarch=arm64
source=(
	"https://github.com/adoptium/temurin21-binaries/releases/download/jdk-21.0.9%2B10/OpenJDK21U-jre_aarch64_linux_hotspot_21.0.9_10.tar.gz"
)
hash=(
	"sha256:1d041073c65e834bdb4da732485a54ff829859dcd1549e7992f15bd73341be29"
)
build() {
	cd "${source_dir}"
	mkdir -p /usr/local/lib/jvm
	cp -r jdk-21.0.9+10-jre /usr/local/lib/jvm/
	ln -sf /usr/local/lib/jvm/jdk-21.0.9+10-jre/bin/java /usr/local/bin/java
	ln -sf /usr/local/lib/jvm/jdk-21.0.9+10-jre/bin/keytool /usr/local/bin/keytool
}
