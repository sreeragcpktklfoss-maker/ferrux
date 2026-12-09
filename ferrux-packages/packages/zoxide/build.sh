# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=zoxide
pkgver=0.11.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/ajeetdsouza/zoxide/releases/download/v0.11.0/zoxide-0.11.0-aarch64-unknown-linux-musl.tar.gz"
)
hash=(
    "sha256:e45793bd38b9ef8aedfda080180a8e34a34ff09a66b0c01f4c610d7ef0ee1bf5"
)
build() {
    cd "${source_dir}"
    cp zoxide /usr/local/bin/zoxide
    chmod +x /usr/local/bin/zoxide
    # Generate shell completions
    ./zoxide init bash > /usr/local/share/bash-completion/completions/zoxide 2>/dev/null || true
    ./zoxide init zsh > /usr/local/share/zsh/site-functions/_zoxide 2>/dev/null || true
    ./zoxide init fish > /usr/local/share/fish/vendor_completions.d/zoxide.fish 2>/dev/null || true
}
