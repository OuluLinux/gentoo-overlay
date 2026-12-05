# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# The port builds from port/ alone: none of the repository's submodules are needed.
EGIT_SUBMODULES=()

inherit cmake desktop git-r3 toolchain-funcs xdg

DESCRIPTION="reG2 (SeppoPakonen fork, live): native GTA2 engine built from the decompiled source, needs your own copy of the game"
HOMEPAGE="https://github.com/SeppoPakonen/reG2"
EGIT_REPO_URI="https://github.com/SeppoPakonen/reG2.git"
EGIT_BRANCH="dev"

LICENSE="AGPL-3+ LGPL-2.1+ MIT all-rights-reserved"
SLOT="0"
KEYWORDS=""
IUSE=""

RDEPEND="
	app-arch/libarchive
	app-arch/unshield
	media-libs/libsdl3
	media-libs/openal
	virtual/opengl
"
DEPEND="${RDEPEND}"
BDEPEND="
	llvm-core/clang
	llvm-core/lld
	virtual/pkgconfig
"

src_configure() {
	# The port is written for clang: it uses clang's MS extensions and asm blocks, and links with lld's options.
	export CC=clang CXX=clang++
	append-ldflags -fuse-ld=lld

	local mycmakeargs=(
		-DGTA2_VERSION=0.9.0-9999
		# Updates come from Portage, not from the game.
		-DGTA2_UPDATE_CHECK=OFF
	)
	# Build the port's CMake project, not the repository root's (the 1999 VC6 build).
	CMAKE_USE_DIR="${S}/port" cmake_src_configure
}

src_install() {
	local app_id=io.github.reG2_project.reG2

	dobin "${BUILD_DIR}/reg2"

	sed -e "s|@APP_ID@|${app_id}|g" port/packaging/linux/reG2.desktop > "${T}/${app_id}.desktop" || die
	domenu "${T}/${app_id}.desktop"
	newicon -s 256 port/resources/reg2_256.png "${app_id}.png"
	newicon -s 512 port/resources/reg2_512.png "${app_id}.png"

	einstalldocs
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "reG2 needs your own copy of GTA2. The free 2004 Rockstar Classics release works."
	elog "Start 'reg2' and it asks for the game: an existing install, an installer or a disc image."
	elog "The 2004 installer is on https://archive.org/details/gta2_rockstar-classics"
	elog ""
	elog "Game data, settings and saves go to \${XDG_DATA_HOME:-~/.local/share}/reG2/."
	elog "GTA2_DIR can name a game folder instead."
}
