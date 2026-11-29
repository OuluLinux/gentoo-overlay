# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

ZIG_SLOT="0.16"
inherit zig

DESCRIPTION="Open-source drop-in replacement for the Miles Sound System (MSS) library"
HOMEPAGE="https://github.com/maci0/openmiles"
SRC_URI="https://github.com/maci0/openmiles/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+soundfont"

BDEPEND="
	virtual/pkgconfig
"
DEPEND=""
RDEPEND="
	soundfont? (
		media-sound/fluid-soundfont
	)
	!media-libs/softmiles
"

DOCS=( "README.md" "CHANGELOG.md" "docs/API_STATUS.md" )

PATCHES=(
	"${FILESDIR}/${P}-install-tests.patch"
)

src_prepare() {
	zig_src_prepare
}

src_configure() {
	local my_zbs_args=(
		-Dmss-version=9
		--release=fast
	)

	zig_src_configure
}

src_install() {
	zig_src_install

	# Provide symlink so both <mss.h> and <openmiles/mss.h> work
	dosym -r /usr/include/mss.h /usr/include/openmiles/mss.h

	# Generate and install pkg-config file
	cat <<- _EOF_ > "${T}/openmiles.pc" || die
prefix=${EPREFIX}/usr
exec_prefix=\${prefix}
libdir=\${exec_prefix}/$(get_libdir)
includedir=\${prefix}/include

Name: openmiles
Description: ${DESCRIPTION}
Version: ${PV}
Libs: -L\${libdir} -lmss32
Cflags: -I\${includedir}
_EOF_
	insinto /usr/$(get_libdir)/pkgconfig
	doins "${T}/openmiles.pc"
	dosym openmiles.pc /usr/$(get_libdir)/pkgconfig/mss32.pc
}

pkg_postinst() {
	if use soundfont; then
		elog "A default SoundFont is provided by media-sound/fluid-soundfont"
		elog "at /usr/share/sounds/sf2/FluidR3_GM.sf2"
	else
		elog "MIDI playback in OpenMiles requires a SoundFont (.sf2 file)."
		elog "Install media-sound/fluid-soundfont or provide your own SoundFont."
	fi
}
