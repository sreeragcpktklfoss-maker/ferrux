# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=dust
pkgver=1.2.8
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/bootandy/dust/releases/download/v1.2.8/dust-v1.2.8-aarch64-unknown-linux-gnu.tar.gz"
)
hash=(
    "sha256:261b5232d35313ae02e2a7488be4413fddae8e520a1f6866895a759008130b73"
)
build() {
    cd "${source_dir}"
    cp dust /usr/local/bin/dust
    chmod +x /usr/local/bin/dust
    # Generate shell completions
    ./dust --generate-completion bash > /usr/local/share/bash-completion/completions/dust 2>/dev/null || true
    ./dust --generate-completion zsh > /usr/local/share/zsh/site-functions/_dust 2>/dev/null || true
    ./dust --generate-completion fish > /usr/local/share/fish/vendor_completions.d/dust.fish 2>/dev/null || true
}
