#!/bin/bash -e

. ./include/depinfo.sh

[ -z "$IN_CI" ] && IN_CI=0
[ -z "$WGET" ] && WGET=wget

mkdir -p deps && cd deps

verify_sha256() {
	local file="$1"
	local expected="$2"
	local actual

	if command -v sha256sum >/dev/null; then
		actual=$(sha256sum "$file" | cut -d ' ' -f 1)
	else
		actual=$(shasum -a 256 "$file" | cut -d ' ' -f 1)
	fi
	if [ "$actual" != "$expected" ]; then
		echo "Expected SHA-256 $expected for $file, found $actual" >&2
		return 1
	fi
}

clone_pinned() {
	local repository="$1"
	local revision="$2"
	local destination="$3"
	local with_submodules="${4:-false}"

	mkdir "$destination"
	git -C "$destination" init
	git -C "$destination" remote add origin "$repository"
	git -C "$destination" fetch --depth 1 origin "$revision"
	git -C "$destination" checkout --detach FETCH_HEAD
	if [ "$with_submodules" = true ]; then
		git -C "$destination" submodule update --init --recursive --depth 1
	fi
}

# mbedtls
if [ ! -d mbedtls ]; then
	archive=$(mktemp)
	$WGET "https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-$v_mbedtls/mbedtls-$v_mbedtls.tar.bz2" -O "$archive"
	verify_sha256 "$archive" "$v_mbedtls_sha256"
	mkdir mbedtls
	tar -xjf "$archive" -C mbedtls --strip-components=1
	rm "$archive"
fi

#libxml2
if [ ! -d libxml2 ]; then
	archive=$(mktemp)
	$WGET "https://gitlab.gnome.org/GNOME/libxml2/-/archive/v$v_libxml2/libxml2-v$v_libxml2.tar.gz" -O "$archive"
	verify_sha256 "$archive" "$v_libxml2_sha256"
	mkdir libxml2
	tar -xzf "$archive" -C libxml2 --strip-components=1
	rm "$archive"
fi

# dav1d
[ ! -d dav1d ] && \
	clone_pinned https://github.com/videolan/dav1d.git "$v_dav1d" dav1d

# ffmpeg
if [ ! -d ffmpeg ]; then
	clone_pinned https://github.com/FFmpeg/FFmpeg.git "$v_ffmpeg_commit" ffmpeg
	cd ffmpeg
	git apply ../../patches/ffmpeg_force_mpegts.patch
	cd ..
fi

# freetype2
[ ! -d freetype2 ] && \
	clone_pinned https://gitlab.freedesktop.org/freetype/freetype.git "$v_freetype_commit" freetype2 true

# fribidi
if [ ! -d fribidi ]; then
	archive=$(mktemp)
	$WGET "https://github.com/fribidi/fribidi/releases/download/v$v_fribidi/fribidi-$v_fribidi.tar.xz" -O "$archive"
	verify_sha256 "$archive" "$v_fribidi_sha256"
	mkdir fribidi
	tar -xJf "$archive" -C fribidi --strip-components=1
	rm "$archive"
fi

# harfbuzz
if [ ! -d harfbuzz ]; then
	archive=$(mktemp)
	$WGET "https://github.com/harfbuzz/harfbuzz/releases/download/$v_harfbuzz/harfbuzz-$v_harfbuzz.tar.xz" -O "$archive"
	verify_sha256 "$archive" "$v_harfbuzz_sha256"
	mkdir harfbuzz
	tar -xJf "$archive" -C harfbuzz --strip-components=1
	rm "$archive"
fi

# unibreak
if [ ! -d unibreak ]; then
	archive=$(mktemp)
	$WGET "https://github.com/adah1972/libunibreak/releases/download/libunibreak_${v_unibreak/./_}/libunibreak-${v_unibreak}.tar.gz" -O "$archive"
	verify_sha256 "$archive" "$v_unibreak_sha256"
	mkdir unibreak
	tar -xzf "$archive" -C unibreak --strip-components=1
	rm "$archive"
fi

# libass
[ ! -d libass ] && \
	clone_pinned https://github.com/libass/libass.git "$v_libass" libass

# lua
if [ ! -d lua ]; then
	archive=$(mktemp)
	$WGET "https://www.lua.org/ftp/lua-$v_lua.tar.gz" -O "$archive"
	verify_sha256 "$archive" "$v_lua_sha256"
	mkdir lua
	tar -xzf "$archive" -C lua --strip-components=1
	rm "$archive"
fi

# libplacebo
[ ! -d libplacebo ] && \
	clone_pinned https://github.com/haasn/libplacebo.git "$v_libplacebo" libplacebo true

# mpv
if [ ! -d mpv ]; then
	clone_pinned https://github.com/mpv-player/mpv.git "$v_mpv" mpv
fi

cd ..
