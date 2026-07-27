#!/bin/bash -e

## Dependency versions
# Make sure to keep v_ndk and v_ndk_n in sync, both are listed on the NDK download page

v_sdk=11076708_latest
v_ndk=r27c
v_ndk_n=27.2.12479018
v_sdk_platform=34
v_sdk_build_tools=34.0.0

v_lua=5.2.4
v_lua_sha256=b9e2e4aad6789b3b63a056d442f7b39f0ecfca3ae0f1fc0ae4e9614401b69f4b
v_unibreak=6.1
v_unibreak_sha256=cc4de0099cf7ff05005ceabff4afed4c582a736abc38033e70fdac86335ce93f
v_harfbuzz=10.1.0
v_harfbuzz_sha256=6ce3520f2d089a33cef0fc48321334b8e0b72141f6a763719aaaecd2779ecb82
v_fribidi=1.0.16
v_fribidi_sha256=1b1cde5b235d40479e91be2f0e88a309e3214c8ab470ec8a2744d82a5a9ea05c
v_freetype=2-13-3
v_mbedtls=3.6.2
v_mbedtls_sha256=8b54fb9bcf4d5a7078028e0520acddefb7900b3e66fec7f7175bb5b7d85ccdca
v_libxml2=2.13.5
v_libxml2_sha256=37cdec8cd20af8ab0decfa2419b09b4337c2dbe9da5615d2a26f547449fecf2a
v_ffmpeg=n7.1
v_ffmpeg_commit=b08d7969c550a804a59511c7b83f2dd8cc0499b8
v_freetype_commit=42608f77f20749dd6ddc9e0536788eaad70ea4b5
v_dav1d=af5cf2b1e7f03d6f6de84477e1ca8eed1f3eb03d
v_libass=534a5f8299c5ab3c2782856fcb843bfea47b7afc
v_libplacebo=0728aa215565d5060ebc9930ff14bde4dabcb315
v_mpv=d82701962f99051a18d65c215b70d41ebadd9a22
v_gas_preprocessor=a120373ba30de06675d8c47617b315beef16c88e
v_gas_preprocessor_sha256=0c56e6f495bf49b58c71bf755837ebcac7b537d9489c2bab49255d4d7f4448ae


## Dependency tree
# I would've used a dict but putting arrays in a dict is not a thing

dep_mbedtls=()
dep_libxml2=()
dep_dav1d=()
dep_ffmpeg=(mbedtls dav1d libxml2)
dep_freetype2=()
dep_fribidi=()
dep_harfbuzz=()
dep_unibreak=()
dep_libass=(freetype2 fribidi harfbuzz unibreak)
dep_lua=()
dep_libplacebo=()
dep_mpv=(ffmpeg libass lua libplacebo)
dep_mpv_android=(mpv)


## for CI workflow

# pinned ffmpeg revision
v_ci_ffmpeg=n7.1

# filename used to uniquely identify a build prefix
ci_tarball="prefix-ndk-${v_ndk}-lua-${v_lua}-unibreak-${v_unibreak}-harfbuzz-${v_harfbuzz}-fribidi-${v_fribidi}-freetype-${v_freetype}-mbedtls-${v_mbedtls}-ffmpeg-${v_ci_ffmpeg}.tgz"
