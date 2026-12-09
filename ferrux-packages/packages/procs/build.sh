# Termux packages build script
# Maintainer: Ferrux Project <ferrux@ferra.stack>
pkgname=procs
pkgver=0.14.12
pkgrel=1
targetarch=arm64
source=(
    "https://github.com/dalance/procs/releases/download/v0.14.12/procs-v0.14.12-aarch64-linux.zip"
)
hash=(
    "sha256:74b4f82acc6fe553cbd5af20ba0baac420b42bef9bb0cbb38fef14b8317d9f91"
)
build() {
    cd "${source_dir}"
    cp procs /usr/local/bin/procs
    chmod +x /usr/local/bin/procs
    # Generate shell completions
    ./procs --gen-completion-out bash > /usr/local/share/bash-completion/completions/procs 2>/dev/null || true
    ./procs --gen-completion-out zsh > /usr/local/share/zsh/site-functions/_procs 2>/dev/null || true
    ./procs --gen-completion-out fish > /usr/local/share/fish/vendor_completions.d/procs.fish 2>/dev/null || true
}
