# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=neovim
pkgver=0.11.4
pkgrel=1
targetarch=arm64
source=(
	"https://github.com/neovim/neovim/releases/download/v0.11.4/nvim-linux-arm64.tar.gz"
)
hash=(
	"sha256:684e4262d2296e469cb43f0d05edbbb52b960b7f117bed6b22936fc768993cd9"
)
build() {
	cd "${source_dir}"
	install -Dm755 nvim-linux-arm64/bin/nvim /usr/local/bin/nvim
	mkdir -p /usr/local/share
	cp -r nvim-linux-arm64/share/nvim /usr/local/share/nvim
}
