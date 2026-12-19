set(YOCTO_SDK_ROOT "/opt/rz-vlp/5.0.11" CACHE PATH "Yocto SDK installation directory")
list(APPEND CMAKE_TRY_COMPILE_PLATFORM_VARIABLES YOCTO_SDK_ROOT)

if(DEFINED ENV{OECORE_NATIVE_SYSROOT} AND NOT "$ENV{OECORE_NATIVE_SYSROOT}" STREQUAL "")
    set(yocto_native_sysroot "$ENV{OECORE_NATIVE_SYSROOT}")
else()
    set(yocto_native_sysroot "${YOCTO_SDK_ROOT}/sysroots/x86_64-pokysdk-linux")
    set(ENV{OECORE_NATIVE_SYSROOT} "${yocto_native_sysroot}")
endif()

get_filename_component(yocto_sysroots "${yocto_native_sysroot}" DIRECTORY)
if("$ENV{OECORE_TARGET_SYSROOT}" STREQUAL "")
    set(ENV{OECORE_TARGET_SYSROOT} "${yocto_sysroots}/cortexa55-poky-linux")
endif()
if("$ENV{SDKTARGETSYSROOT}" STREQUAL "")
    set(ENV{SDKTARGETSYSROOT} "$ENV{OECORE_TARGET_SYSROOT}")
endif()

set(yocto_qt_toolchain "${yocto_native_sysroot}/usr/share/cmake/Qt6Toolchain.cmake")
if(NOT EXISTS "${yocto_qt_toolchain}")
    message(FATAL_ERROR
        "Yocto Qt toolchain not found: ${yocto_qt_toolchain}. "
        "Set YOCTO_SDK_ROOT to the SDK installation directory or load its environment-setup script.")
endif()

include("${yocto_qt_toolchain}")
