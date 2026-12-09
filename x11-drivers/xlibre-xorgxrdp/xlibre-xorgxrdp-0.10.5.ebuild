# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools

DESCRIPTION="XLibre driver modules for xrdp"
HOMEPAGE="https://github.com/neutrinolabs/xorgxrdp"
SRC_URI="https://github.com/neutrinolabs/${PN/xlibre-/}/releases/download/v${PV}/${PN/xlibre-/}-${PV}.tar.gz"
S="${WORKDIR}/xorgxrdp-${PV}"

LICENSE="X11"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	>=net-misc/xrdp-0.10.2
	x11-base/xlibre-server:=[xorg]
	!net-misc/xorgxrdp
"
DEPEND="${RDEPEND}"
BDEPEND="
	dev-lang/nasm
	virtual/pkgconfig
"

PATCHES=(
	"${FILESDIR}/${P}-configure-ac.patch"
	"${FILESDIR}/${P}-rdpkeyb-display.patch"
)

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	econf --disable-glamor
}

pkg_postinst() {
	elog "Rebuild xlibre-xorgxrdp after major xlibre-server upgrades if the module ABI changes."
}
