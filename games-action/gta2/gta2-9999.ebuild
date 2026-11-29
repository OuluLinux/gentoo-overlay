# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake desktop xdg git-r3

DESCRIPTION="Grand Theft Auto 2 cross-platform modern engine port"
HOMEPAGE="https://github.com/SeppoPakonen/gta2_re_sdl"
EGIT_REPO_URI="https://github.com/SeppoPakonen/gta2_re_sdl.git"

LICENSE="all-rights-reserved"
SLOT="0"
KEYWORDS=""
IUSE="ffmpeg +sdl2 sdl3"
REQUIRED_USE="^^ ( sdl2 sdl3 )"

RDEPEND="
	|| (
		media-libs/softmiles
		media-libs/openmiles
	)
	virtual/opengl
	ffmpeg? (
		media-video/ffmpeg:=
	)
	sdl2? (
		media-libs/libsdl2[opengl,sound,video]
	)
	sdl3? (
		media-libs/libsdl3[opengl]
	)
"
DEPEND="${RDEPEND}"
BDEPEND="
	virtual/pkgconfig
"

src_prepare() {
	cmake_src_prepare
	if ! use ffmpeg; then
		sed -i -e '/pkg_check_modules(FFMPEG/s/FFMPEG/NO_FFMPEG/' Source/hal/CMakeLists.txt || die
	fi
}

src_configure() {
	local mycmakeargs=(
		-DGTA2_BACKEND=$(usex sdl3 SDL3 SDL2)
		-DGTA2_MATCHING_BUILD=OFF
	)
	cmake_src_configure
}

src_install() {
	dobin "${BUILD_DIR}/gta2"
	domenu packaging/linux/gta2.desktop
	newicon -s 48 android/app/src/main/res/mipmap-mdpi/ic_launcher.png gta2.png
	newicon -s 72 android/app/src/main/res/mipmap-hdpi/ic_launcher.png gta2.png
	newicon -s 96 android/app/src/main/res/mipmap-xhdpi/ic_launcher.png gta2.png
	newicon -s 192 android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png gta2.png
	einstalldocs
}

pkg_postinst() {
	xdg_pkg_postinst
	elog "GTA2 requires original game assets (data/ folder) to run."
	elog "The game automatically looks for assets in:"
	elog "  - ~/.wine/drive_c/Program Files (x86)/Rockstar Games/GTA2"
	elog "  - ~/.wine/drive_c/Program Files/Rockstar Games/GTA2"
	elog "  - Or via GTA2_ROOT / GTA2_DATA_DIR environment variable:"
	elog "      export GTA2_ROOT=\"/path/to/GTA2\""
	elog "  - Or within the current working directory."
}
