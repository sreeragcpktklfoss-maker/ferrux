# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=fzf
pkgver=0.75.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/junegunn/fzf/releases/download/v0.75.0/fzf-0.75.0-linux_arm64.tar.gz"
)
hash=(
    "sha256:bd0717badb6a5620387e014bb94209aac4d9eab6ab77b5348eabb0833aeb4d59"
)
build() {
    cd "${source_dir}"
    cp fzf /usr/local/bin/fzf
    chmod +x /usr/local/bin/fzf
    # fzf includes shell extensions - install them
    mkdir -p /usr/local/share/fzf
    cp -r shell /usr/local/share/fzf/ 2>/dev/null || true
    # Generate shell completions
    ./fzf --bash > /usr/local/share/bash-completion/completions/fzf 2>/dev/null || true
    ./fzf --zsh > /usr/local/share/zsh/site-functions/_fzf 2>/dev/null || true
    ./fzf --fish > /usr/local/share/fish/vendor_completions.d/fzf.fish 2>/dev/null || true
}
