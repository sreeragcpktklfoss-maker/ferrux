# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=lazygit
pkgver=0.67.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/jesseduffield/lazygit/releases/download/v0.67.0/lazygit_0.67.0_linux_arm64.tar.gz"
)
hash=(
    "sha256:9d526b51c288110f5bf5d799075ba877705d350ca19537d2b8d8a7c8e5c2b1db"
)
build() {
    cd "${source_dir}"
    cp lazygit /usr/local/bin/lazygit
    chmod +x /usr/local/bin/lazygit
    # Generate shell completions
    ./lazygit --generate-completion-script bash > /usr/local/share/bash-completion/completions/lazygit 2>/dev/null || true
    ./lazygit --generate-completion-script zsh > /usr/local/share/zsh/site-functions/_lazygit 2>/dev/null || true
    ./lazygit --generate-completion-script fish > /usr/local/share/fish/vendor_completions.d/lazygit.fish 2>/dev/null || true
}
