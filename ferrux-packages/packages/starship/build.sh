# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=starship
pkgver=1.28.0
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/starship/starship/releases/download/v1.28.0/starship-aarch64-unknown-linux-musl.tar.gz"
)
hash=(
    "sha256:a56434b371c267310a52ab747b4fc21af4bab083f6b7f42e5029dd1b10da6f62"
)
build() {
    cd "${source_dir}"
    cp starship /usr/local/bin/starship
    chmod +x /usr/local/bin/starship
    # Generate shell completions
    ./starship completions bash > /usr/local/share/bash-completion/completions/starship 2>/dev/null || true
    ./starship completions zsh > /usr/local/share/zsh/site-functions/_starship 2>/dev/null || true
    ./starship completions fish > /usr/local/share/fish/vendor_completions.d/starship.fish 2>/dev/null || true
}
