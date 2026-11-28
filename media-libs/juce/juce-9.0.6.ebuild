# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PYTHON_COMPAT=( python3_{10..14} )
inherit cmake desktop python-any-r1 xdg

MY_P="JUCE-${PV}"

DESCRIPTION="Cross-platform C++ application framework for audio and GUI applications"
HOMEPAGE="https://juce.com https://github.com/juce-framework/JUCE"
SRC_URI="https://github.com/juce-framework/JUCE/archive/refs/tags/${PV}.tar.gz -> ${MY_P}.tar.gz"

S="${WORKDIR}/${MY_P}"

LICENSE="AGPL-3 ISC"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="debug demo doc extras jack jucer ladspa"

RDEPEND="
	media-libs/alsa-lib
	media-libs/flac
	media-libs/fontconfig
	>=media-libs/freetype-2
	media-libs/libjpeg-turbo:=
	media-libs/libpng:=
	media-libs/libvorbis
	net-misc/curl
	sys-libs/zlib
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXinerama
	x11-libs/libXrandr
	x11-libs/libXrender
	jack? ( virtual/jack )
	ladspa? ( media-libs/ladspa-sdk )
	jucer? (
		x11-libs/gtk+:3
	)
"
DEPEND="${RDEPEND}
	media-libs/freeglut
	media-libs/lv2
	media-libs/mesa
"
BDEPEND="
	virtual/pkgconfig
	doc? (
		${PYTHON_DEPS}
		app-text/doxygen
		media-gfx/graphviz
	)
"

EXTRAS_PKG_BUILD=(
	AudioPerformanceTest
	AudioPluginHost
	BinaryBuilder
	NetworkGraphicsDemo
	UnitTestRunner
)

pkg_setup() {
	use doc && python-any-r1_pkg_setup
}

src_prepare() {
	# Patch lv2 helper install path
	sed -i -e 's:bin/JUCE-${JUCE_VERSION}:bin:' CMakeLists.txt || die

	# Patch default module path in Projucer to system JUCE modules directory
	sed -i -e 's:"~/JUCE/modules":"/usr/share/juce/modules":' extras/Projucer/Source/Settings/jucer_StoredSettings.cpp || die

	cmake_src_prepare
}

src_configure() {
	local mycmakeargs=(
		-DJUCE_COPY_PLUGIN_AFTER_BUILD=ON
		-DJUCE_INSTALL_DESTINATION=share/juce
		-DJUCE_TOOL_INSTALL_DIR=bin
		-DJUCE_BUILD_EXAMPLES=$(usex demo ON OFF)
		-DJUCE_BUILD_EXTRAS=$(usex jucer ON $(usex extras ON OFF))
	)
	cmake_src_configure
}

src_compile() {
	cmake_src_compile

	if use doc; then
		cd "${S}/docs/doxygen" || die
		${EPYTHON} build.py || die
	fi
}

src_install() {
	cmake_src_install

	if use jucer; then
		local projucer_bin
		projucer_bin=$(find "${BUILD_DIR}/extras/Projucer" -type f -name Projucer -perm /111)
		[[ -x "${projucer_bin}" ]] || die "Projucer executable not found"
		dobin "${projucer_bin}"
		doman "${FILESDIR}/Projucer.1"
		domenu "${FILESDIR}/Projucer.desktop"
		newicon -s 512 "${S}/examples/Assets/juce_icon.png" Projucer.png
		insinto /usr/share/mime/application
		doins "${FILESDIR}/juce-tools.xml"
	fi

	if use extras; then
		local extra extra_bin
		for extra in "${EXTRAS_PKG_BUILD[@]}"; do
			extra_bin=$(find "${BUILD_DIR}/extras/${extra}" -type f -name "${extra}" -perm /111)
			[[ -x "${extra_bin}" ]] || die "${extra} executable not found"
			dobin "${extra_bin}"
		done
	fi

	# Create compatibility symlink for Projucer and projects expecting /usr/share/juce/modules
	dosym -r "/usr/include/${MY_P}/modules" /usr/share/juce/modules

	if use doc; then
		local HTML_DOCS=( docs/doxygen/doc/. )
		einstalldocs
	fi
}
