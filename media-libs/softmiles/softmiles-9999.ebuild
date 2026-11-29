# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools

DESCRIPTION="Miles Sound System portable Linux audio library"
HOMEPAGE="https://github.com/OuluLinux/SoftMiles"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/OuluLinux/SoftMiles.git"
else
	SRC_URI="https://github.com/OuluLinux/SoftMiles/archive/refs/heads/main.zip -> ${P}.zip"
	S="${WORKDIR}/SoftMiles-main"
	KEYWORDS="~amd64"
	BDEPEND="app-arch/unzip"
fi

LICENSE="all-rights-reserved"
SLOT="0"
IUSE="+fluidsynth static-libs"

RDEPEND="
	media-libs/openal
	fluidsynth? (
		>=media-sound/fluidsynth-2.0.0:=
		media-sound/fluid-soundfont
	)
	!media-libs/openmiles
"
DEPEND="
	${RDEPEND}
"
BDEPEND+="
	virtual/pkgconfig
"

DOCS=( "README.md" "LICENSE" )

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	local myeconfargs=(
		$(use_with fluidsynth)
		$(use_enable static-libs static)
	)
	econf "${myeconfargs[@]}"
}

src_install() {
	default

	# Provide libmss32.so compatibility symlink
	dosym -r /usr/$(get_libdir)/libmss.so /usr/$(get_libdir)/libmss32.so

	find "${ED}" -name '*.la' -delete || die
}
