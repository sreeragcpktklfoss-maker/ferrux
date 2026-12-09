# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=bottom
pkgver=0.15.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/ClementTsang/bottom/releases/download/0.15.0/bottom_aarch64-unknown-linux-gnu.tar.gz"
)
hash=(
    "sha256:7ad2dc4db2469cc1a5b6071fa59cdf2d7c76e2c44f7582e5d9b95b6d9a4b414a"
)
build() {
    cd "${source_dir}"
    cp btm /usr/local/bin/btm
    chmod +x /usr/local/bin/btm
    # Generate shell completions
    ./btm --gen-completion bash > /usr/local/share/bash-completion/completions/btm 2>/dev/null || true
    ./btm --gen-completion zsh > /usr/local/share/zsh/site-functions/_btm 2>/dev/null || true
    ./btm --gen-completion fish > /usr/local/share/fish/vendor_completions.d/btm.fish 2>/dev/null || true
}
