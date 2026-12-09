# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=eza
pkgver=0.23.5
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/eza-community/eza/releases/download/v0.23.5/eza_aarch64-unknown-linux-gnu.tar.gz"
)
hash=(
    "sha256:40b87ae8628aa2ff0f0d2dc24ab52f689631366385c3da630bae745671fd71ec"
)
build() {
    cd "${source_dir}"
    cp eza /usr/local/bin/eza
    chmod +x /usr/local/bin/eza
    ./eza --generate-completion-script bash > /usr/local/share/bash-completion/completions/eza 2>/dev/null || true
    ./eza --generate-completion-script zsh > /usr/local/share/zsh/site-functions/_eza 2>/dev/null || true
    ./eza --generate-completion-script fish > /usr/local/share/fish/vendor_completions.d/eza.fish 2>/dev/null || true
}
