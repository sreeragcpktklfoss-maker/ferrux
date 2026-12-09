# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=bat
pkgver=0.27.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/sharkdp/bat/releases/download/v0.27.0/bat-v0.27.0-aarch64-unknown-linux-gnu.tar.gz"
)
hash=(
    "sha256:42227d776ba1ee48f7f66d666264e36fbfcb826104bea565b740a6240727635e"
)
build() {
    cd "${source_dir}"
    cp bat /usr/local/bin/bat
    chmod +x /usr/local/bin/bat
    # Generate shell completions
    ./bat --generate-completion bash > /usr/local/share/bash-completion/completions/bat 2>/dev/null || true
    ./bat --generate-completion zsh > /usr/local/share/zsh/site-functions/_bat 2>/dev/null || true
    ./bat --generate-completion fish > /usr/local/share/fish/vendor_completions.d/bat.fish 2>/dev/null || true
    # Also install cat alias
    ln -sf /usr/local/bin/bat /usr/local/bin/cat 2>/dev/null || true
}
