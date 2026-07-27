#!/bin/bash

set -euo pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
OUTPUT_PATH=${1:-"$ROOT_DIR/aniyomi-mpv-lib-source.tar.gz"}
OUTPUT_PATH=$(realpath -m "$OUTPUT_PATH")
DEPS_DIR="$ROOT_DIR/buildscripts/deps"
GAS_PREPROCESSOR="$ROOT_DIR/buildscripts/sdk/bin/gas-preprocessor.pl"

. "$ROOT_DIR/buildscripts/include/depinfo.sh"

assert_revision() {
	local dependency="$1"
	local expected="$2"
	local actual
	actual=$(git -C "$DEPS_DIR/$dependency" rev-parse HEAD)
	if [ "$actual" != "$expected" ]; then
		echo "Expected $dependency revision $expected, found $actual" >&2
		exit 1
	fi
}

assert_revision dav1d "$v_dav1d"
assert_revision ffmpeg "$v_ffmpeg_commit"
assert_revision freetype2 "$v_freetype_commit"
assert_revision libass "$v_libass"
assert_revision libplacebo "$v_libplacebo"
assert_revision mpv "$v_mpv"

for dependency in freetype2 libplacebo; do
	if git -C "$DEPS_DIR/$dependency" submodule status --recursive | grep -Eq '^[+-U]'; then
		echo "$dependency contains an uninitialized, mismatched, or conflicted submodule" >&2
		exit 1
	fi
done

if [ ! -f "$GAS_PREPROCESSOR" ]; then
	echo "Missing downloaded gas-preprocessor.pl" >&2
	exit 1
fi
if [ "$(sha256sum "$GAS_PREPROCESSOR" | cut -d ' ' -f 1)" != "$v_gas_preprocessor_sha256" ]; then
	echo "Downloaded gas-preprocessor.pl does not match its pinned SHA-256" >&2
	exit 1
fi

STAGING_DIR=$(mktemp -d)
trap 'rm -rf "$STAGING_DIR"' EXIT
SOURCE_ROOT="$STAGING_DIR/aniyomi-mpv-lib-source"
mkdir -p "$SOURCE_ROOT"

git -C "$ROOT_DIR" archive HEAD | tar -x -C "$SOURCE_ROOT"
cp -a "$DEPS_DIR" "$SOURCE_ROOT/buildscripts/deps"
mkdir -p "$SOURCE_ROOT/buildscripts/sdk/bin"
cp "$GAS_PREPROCESSOR" "$SOURCE_ROOT/buildscripts/sdk/bin/gas-preprocessor.pl"
find "$SOURCE_ROOT/buildscripts/deps" -name .git -type f -delete
find "$SOURCE_ROOT/buildscripts/deps" -name .git -type d -prune -exec rm -rf {} +

cat > "$SOURCE_ROOT/SOURCE-LOCK.txt" <<LOCK
wrapper=$(git -C "$ROOT_DIR" rev-parse HEAD)
android_command_line_tools=$v_sdk
android_ndk=$v_ndk_n
android_sdk_platform=$v_sdk_platform
android_build_tools=$v_sdk_build_tools
gas_preprocessor=$v_gas_preprocessor
gas_preprocessor_sha256=$v_gas_preprocessor_sha256
mbedtls=$v_mbedtls
mbedtls_archive_sha256=$v_mbedtls_sha256
libxml2=$v_libxml2
libxml2_archive_sha256=$v_libxml2_sha256
dav1d=$v_dav1d
ffmpeg_tag=$v_ffmpeg
ffmpeg=$v_ffmpeg_commit
freetype=$v_freetype_commit
fribidi=$v_fribidi
fribidi_archive_sha256=$v_fribidi_sha256
harfbuzz=$v_harfbuzz
harfbuzz_archive_sha256=$v_harfbuzz_sha256
libunibreak=$v_unibreak
libunibreak_archive_sha256=$v_unibreak_sha256
libass=$v_libass
lua=$v_lua
lua_archive_sha256=$v_lua_sha256
libplacebo=$v_libplacebo
mpv=$v_mpv
LOCK

for dependency in freetype2 libplacebo; do
	git -C "$DEPS_DIR/$dependency" submodule status --recursive |
		sed "s|^|${dependency}_submodule=|" >> "$SOURCE_ROOT/SOURCE-LOCK.txt"
done

tar \
	--sort=name \
	--mtime='UTC 1970-01-01' \
	--owner=0 \
	--group=0 \
	--numeric-owner \
	-cf - \
	-C "$STAGING_DIR" \
	aniyomi-mpv-lib-source |
	gzip -n > "$OUTPUT_PATH"

sha256sum "$OUTPUT_PATH"
