# Mesa Panfrost prebuilts

Mesa EGL/GLES (gallium panfrost) and PanVK for the Exynos9820 Mali-G76,
installed to /vendor for both ABIs. Built by build-mesa.sh:

- Mesa source: the ROM checkout of external/mesa3d, unmodified,
  commit 875160ed32cc5bc32777fa04870a0a57ed38c987 (26.1.0-devel).
- Android platform build (not the NDK stub): Mesa links the ROM's vendor
  and LLNDK libraries and enables its gralloc4 backend, which reads the
  DRM fourcc, modifier and plane layouts of each buffer from Exynos
  gralloc4 metadata (IMapper 4.0). This is what lets the GPU import YUV
  buffers (camera, video, the codec2 filter plugin).
- Toolchain: Android NDK 29.0.14206865 for bionic and C (API 34). C++ uses the
  platform libc++ headers of the ROM's vendor clang (r596125) and links
  the ROM's libc++.so, matching libgralloctypes and libhidlbase.
  liblog, libnativewindow and libsync are linked against the ROM's
  vendor (LLNDK) stubs, as Soong links vendor modules.
- libdrm 2.4.124 linked statically.
- Host tools mesa_clc, vtn_bindgen2 and panfrost_compile built natively
  from the same Mesa commit (LLVM 21).
- Options: platforms=android, platform-sdk-version=34,
  gallium-drivers=panfrost, vulkan-drivers=panfrost, no LLVM, release,
  debug info stripped (llvm-strip --strip-unneeded).

Runtime dependencies: libc++, libcutils, libhardware, libz, libutils,
libhidlbase, libgralloctypes and android.hardware.graphics.mapper@4.0
(vendor), liblog, libsync and libnativewindow (LLNDK). These are the same
libraries the Mali libGLES_mali.so used.

PanVK refuses Bifrost (v6/v7) unless
debug.mesa.pan.i.want.a.broken.vulkan.driver=1 is set, and then reports
Vulkan 1.0; the device tree therefore advertises no Vulkan feature.

## Rebuilding

Rebuild after the ROM's vendor libraries change ABI: `build-mesa.sh` links
against `out/target/product/<device>`. Run on the Linux build host after a ROM
build has produced the vendor libraries and generated Soong headers.

The recipe uses the existing local workspace paths declared at the top of
`build-mesa.sh`. The ROM is under `$HOME/infinity`; build output is under
`$HOME/panfrost-mesa`. The NDK and host-tool workspace must already exist at
the paths specified in the script. The existing product and ABI overrides
remain available:

```sh
PRODUCT=beyond2lte ABIS='arm64 arm' SDK=34 bash build-mesa.sh
```

The host-tool workspace contains `python-env`, `native-mesa-build` and
`sources/libdrm`. The existing local paths are unchanged.
The script still uses platform clang r596125, API 34, the original Mesa/libdrm
options and the same output layout (`stripped-arm64`, `stripped-arm`). It does
not install or replace the checked-in vendor binaries automatically.

## Binary provenance

SHA-256:

    7e017e363d495fe95b9c14a4ae5d2a27464a7538915b9efb0dbca43fdcdbc3d5  lib/libEGL_mesa.so
    51bcd7c129a945100c35a4592e76c44d1fd2caaf75cf98d94189ddff8776f95b  lib/libGLESv1_CM_mesa.so
    deb85059a9303dbd2e6f39bc4e6aec703d0bac9324fbb7e3224eb4235c6c9237  lib/libGLESv2_mesa.so
    a2c95a8bcf7352f067dd7952b110b683c509129ce5b33cbfd66fd67da687ecf4  lib/libgallium_dri.so
    db83effafe90d6aea76ba89d2f1fbe178aa18c255726b3ed37d8d2097756bf4a  lib/libvulkan_panfrost.so
    2d9b3cabe0e702dd4a052f4af6319f255c2b34b475e58905a36ac2fc84cbe203  lib64/libEGL_mesa.so
    c1a33e7d65dbca54a78f3aed4df5856599b5033a03ce614f9b085cf4a4aeb55e  lib64/libGLESv1_CM_mesa.so
    3fd4973ed2eab46be4e1764c42b24f61733c2f81e78c4a50694715dbb66e7d4a  lib64/libGLESv2_mesa.so
    39173d2785aa721e39885fca68a8a365f2e0a9d581fc5e803f8dafd1385466b6  lib64/libgallium_dri.so
    71b1bace43273cefe1df5bbe394bcd58efeff5dd6d6ce9cc95c611b7c7c548d0  lib64/libvulkan_panfrost.so
