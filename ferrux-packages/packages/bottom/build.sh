TERMUX_PKG_HOMEPAGE=https://clementtsang.github.io/bottom/
TERMUX_PKG_DESCRIPTION="A cross-platform graphical process/system monitor for the terminal"
TERMUX_PKG_LICENSE="MIT"
TERMUX_PKG_MAINTAINER="@ferrux"
TERMUX_PKG_VERSION="0.15.0"
TERMUX_PKG_SRCURL=https://github.com/ClementTsang/bottom/archive/refs/tags/${TERMUX_PKG_VERSION}.tar.gz
TERMUX_PKG_SHA256=9b38fd551ef9e67bb8dc09a658e7c9594913fc5c43154f264d5b776416ad1c4d
TERMUX_PKG_AUTO_UPDATE=true
TERMUX_PKG_BUILD_IN_SRC=true
# Battery, NVIDIA and ZFS are desktop-only; the default "deploy" feature
# pulls in native probes that are not useful on Android. The fork's default
# cargo install step passes this to cargo (same pattern as starship).
TERMUX_PKG_EXTRA_CONFIGURE_ARGS="--no-default-features"

termux_step_pre_configure() {
	termux_setup_rust
}
