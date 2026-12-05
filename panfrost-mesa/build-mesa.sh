#!/bin/bash
# Cross-build Mesa Panfrost (EGL/GLES + Vulkan) for Android, both ABIs.
# Reuses the NDK, Python env and native Mesa host tools of the earlier
# Rusticl attempt; the Mesa source is the ROM's external/mesa3d (unmodified).
set -euo pipefail

TOP=$HOME/panfrost-mesa
OLD=$HOME/panfrost-rusticl-provider-build.qjLdUn/work
NDK=$HOME/panfrost-rusticl-deps.I5y7uc/dependencies/ndk/android-ndk-r29
TC=$NDK/toolchains/llvm/prebuilt/linux-x86_64/bin
MESA=$HOME/infinity/external/mesa3d
DRM=$OLD/sources/libdrm
API=29
SDK=${SDK:-34}

export PATH=$OLD/python-env/bin:$OLD/native-mesa-build/src/compiler/clc:$OLD/native-mesa-build/src/panfrost/clc:$OLD/native-mesa-build/src/compiler/spirv:$PATH
mkdir -p "$TOP"
cd "$TOP"

cross() { # abi triple cpu_family cpu
	cat > "cross-$1.ini" <<EOF
[binaries]
c = '$TC/$2$API-clang'
cpp = '$TC/$2$API-clang++'
ar = '$TC/llvm-ar'
strip = '$TC/llvm-strip'
pkg-config = '/usr/bin/pkg-config'

[properties]
needs_exe_wrapper = true
pkg_config_libdir = ['$TOP/prefix-$1/lib/pkgconfig']

[built-in options]
cpp_link_args = ['-static-libstdc++']

[host_machine]
system = 'android'
cpu_family = '$3'
cpu = '$4'
endian = 'little'
EOF
}

build_abi() {
	local abi=$1
	echo "=== libdrm $abi"
	rm -rf "drm-$abi" "prefix-$abi"
	meson setup "drm-$abi" "$DRM" --cross-file "cross-$abi.ini" \
		--prefix "$TOP/prefix-$abi" --libdir lib -Ddefault_library=static \
		-Dintel=disabled -Dradeon=disabled -Damdgpu=disabled \
		-Dnouveau=disabled -Dvmwgfx=disabled -Dfreedreno=disabled \
		-Dvc4=disabled -Detnaviv=disabled -Dexynos=disabled \
		-Domap=disabled -Dtegra=disabled -Dcairo-tests=disabled \
		-Dvalgrind=disabled -Dman-pages=disabled -Dtests=false
	ninja -C "drm-$abi" install

	echo "=== mesa $abi"
	rm -rf "mesa-$abi" "out-$abi"
	meson setup "mesa-$abi" "$MESA" --cross-file "cross-$abi.ini" \
		--prefix "$TOP/out-$abi" --libdir lib --buildtype release \
		-Db_ndebug=true \
		-Dplatforms=android -Dplatform-sdk-version=$SDK \
		-Dandroid-stub=true -Dandroid-libbacktrace=disabled \
		-Dandroid-libperfetto=disabled -Dandroid-strict=false \
		-Dgallium-drivers=panfrost -Dvulkan-drivers=panfrost \
		-Dgallium-rusticl=false -Dgallium-va=disabled \
		-Degl=enabled -Dgles1=enabled -Dgles2=enabled -Dopengl=true \
		-Dglx=disabled -Dgbm=disabled -Dllvm=disabled \
		-Degl-lib-suffix=_mesa -Dgles-lib-suffix=_mesa \
		-Dmesa-clc=system -Dprecomp-compiler=system \
		-Dxmlconfig=disabled -Dexpat=disabled -Dzstd=disabled \
		-Dvalgrind=disabled -Dlibunwind=disabled -Dlmsensors=disabled \
		-Dbuild-tests=false -Dperfetto=false -Dvulkan-layers=[] \
		-Dtools=[] -Dvideo-codecs=[]
	ninja -C "mesa-$abi" install
}

cross arm64 aarch64-linux-android aarch64 aarch64
cross arm armv7a-linux-androideabi arm armv7
for abi in ${ABIS:-arm64 arm}; do build_abi "$abi"; done
echo BUILD-OK
