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

Rebuild after the ROM's vendor libraries change ABI (build-mesa.sh links
against out/target/product/<device>).

SHA-256:

    af774c81b300c312c30b471267912334dba2ae212ef06466c0b5ee515ce71cd0  lib/libEGL_mesa.so
    a1d1cf4d9b776929d3298e862e6ce4e29e712c7da1950ff5916a101af563ff19  lib/libGLESv1_CM_mesa.so
    38e10ed0b10480342e1bedb34f946da65773f00e950f212a70cc556c98557274  lib/libGLESv2_mesa.so
    b668147d395f8b082e5435ef564cb4996f95dc0767965fac71199a786faaa176  lib/libgallium_dri.so
    d9aaf357f1d19f75a8f594a8c530475b7cd66b4dffb557e524ace761ffb97445  lib/libvulkan_panfrost.so
    a79c9808b964abbbbf31a7272dbc30f99e8bc4f6b7075aaff9c750b5f81b3bc0  lib64/libEGL_mesa.so
    0fd786f40c901d1425447509ad49965f7d94ccebb5488842585a47227c2afc85  lib64/libGLESv1_CM_mesa.so
    fb4b1a1b1bee74c9572a76885b761281667451693c67922e3026f6d035ee2c2f  lib64/libGLESv2_mesa.so
    089a1c6dd1a098ab04987e85bc1b2fe0740f30da962f382eb0d436db9425b7db  lib64/libgallium_dri.so
    c285ac1e0beb6d9a08ad7f47b452c653155eb89309dae9b99c49116d8b255415  lib64/libvulkan_panfrost.so
