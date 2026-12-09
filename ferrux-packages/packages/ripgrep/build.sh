# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=ripgrep
pkgver=16.0.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/BurntSushi/ripgrep/releases/download/16.0.0/ripgrep-16.0.0-aarch64-unknown-linux-gnu.tar.gz"
)
hash=(
    "sha256:0b0bddcfaf42be1f3c56bf929d70defd1a2d96f2577aecbd7029a3734ddb4740"
)
build() {
    cd "${source_dir}"
    cp rg /usr/local/bin/rg
    chmod +x /usr/local/bin/rg
    # Generate shell completions
    ./rg --generate complete-bash > /usr/local/share/bash-completion/completions/rg 2>/dev/null || true
    ./rg --generate complete-zsh > /usr/local/share/zsh/site-functions/_rg 2>/dev/null || true
    ./rg --generate complete-fish > /usr/local/share/fish/vendor_completions.d/rg.fish 2>/dev/null || true
}
