# Mesa Panfrost prebuilts

Mesa EGL/GLES (gallium panfrost) and PanVK for the Exynos9820 Mali-G76,
installed to /vendor for both ABIs. Built by build-mesa.sh:

- Mesa source: the ROM checkout of external/mesa3d, unmodified,
  commit 875160ed32cc5bc32777fa04870a0a57ed38c987 (26.1.0-devel).
- Toolchain: Android NDK 29.0.14206865, API 29, libc++ linked statically.
- libdrm 2.4.124 linked statically.
- Host tools mesa_clc, vtn_bindgen2 and panfrost_compile built natively
  from the same Mesa commit (LLVM 21).
- Options: platforms=android, platform-sdk-version=34, android-stub,
  gallium-drivers=panfrost, vulkan-drivers=panfrost, no LLVM, release,
  debug info stripped (llvm-strip --strip-unneeded).

Runtime dependencies: libcutils, libhardware, libz (vendor) and liblog,
libsync, libnativewindow (LLNDK).

PanVK refuses Bifrost (v6/v7) unless
debug.mesa.pan.i.want.a.broken.vulkan.driver=1 is set, and then reports
Vulkan 1.0; the device tree therefore advertises no Vulkan feature.

SHA-256:

    00ee2ef260e6b288432203bc241e6a4462563f862928b0748cacf4dba91f690d  lib/libEGL_mesa.so
    e1d079596be70d48e8312b889755a2155a162039dcb3c4b494d21b07fb0ba94a  lib/libgallium_dri.so
    5a449fe23bd82dcd5c851f9976fcaea44720e49b8ba4271630a8d08c23a8c7ac  lib/libGLESv1_CM_mesa.so
    9e52d729c4c20be6d1303ecb776ef40f6e478517a19be98ab90c26fe58aa02ca  lib/libGLESv2_mesa.so
    b6cdebc4dcb711b99b1342cdaed9e943eaac06e2e9e15f8834635a6021f0a745  lib/libvulkan_panfrost.so
    ed76eb5f0df58da38b413f1a0a9d1b2ff82f975d93cf762bdae56250b1f20b4c  lib64/libEGL_mesa.so
    63961ac41f27d73b07f882612fcf8deca2684ef239508257834fd11b1a2e267b  lib64/libgallium_dri.so
    784d1d5cb840117bd7eca73bf3ceaaa682104a2b1ec1f3c7a4e2111f6d24ef87  lib64/libGLESv1_CM_mesa.so
    d48a4d4f6570536a7826260cfaa0df6706ad3b9cee86dc98d6a8127208540a75  lib64/libGLESv2_mesa.so
    91ac0644df1ab7f09df63691a5b6fbc7c7f293da279304249addfd0c20e2deaf  lib64/libvulkan_panfrost.so
