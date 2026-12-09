# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=fd
pkgver=8.7.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/sharkdp/fd/releases/download/v8.7.0/fd-v8.7.0-aarch64-unknown-linux-gnu.tar.gz"
)
hash=(
    "sha256:fe2afd7fbc9234cf2a23fe7d217e8bf97b149f16a442a4f4d6897806f138cb0a"
)
build() {
    cd "${source_dir}"
    cp fd /usr/local/bin/fd
    chmod +x /usr/local/bin/fd
    # Generate shell completions
    ./fd --generate-completion bash > /usr/local/share/bash-completion/completions/fd 2>/dev/null || true
    ./fd --generate-completion zsh > /usr/local/share/zsh/site-functions/_fd 2>/dev/null || true
    ./fd --generate-completion fish > /usr/local/share/fish/vendor_completions.d/fd.fish 2>/dev/null || true
}
