# Project-level configuration.
cmake_minimum_required(VERSION 3.14)
project(Fluxora LANGUAGES CXX)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
set(BINARY_NAME "Fluxora")


# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(SET CMP0063 NEW)

# Define build configuration option.
get_property(IS_MULTICONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(IS_MULTICONFIG)
  set(CMAKE_CONFIGURATION_TYPES "Debug;Profile;Release"
    CACHE STRING "" FORCE)
else()
  if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Debug" CACHE
      STRING "Flutter build mode" FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
      "Debug" "Profile" "Release")
  endif()
endif()
# Define settings for the Profile build mode.
set(CMAKE_EXE_LINKER_FLAGS_PROFILE "${CMAKE_EXE_LINKER_FLAGS_RELEASE}")
set(CMAKE_SHARED_LINKER_FLAGS_PROFILE "${CMAKE_SHARED_LINKER_FLAGS_RELEASE}")
set(CMAKE_C_FLAGS_PROFILE "${CMAKE_C_FLAGS_RELEASE}")
set(CMAKE_CXX_FLAGS_PROFILE "${CMAKE_CXX_FLAGS_RELEASE}")

# Use Unicode for all projects.
add_definitions(-DUNICODE -D_UNICODE)

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_17)
  target_compile_options(${TARGET} PRIVATE /W4 /WX /wd"4100")
  target_compile_options(${TARGET} PRIVATE /EHsc)
  target_compile_definitions(${TARGET} PRIVATE "_HAS_EXCEPTIONS=0")
  target_compile_definitions(${TARGET} PRIVATE "$<$<CONFIG:Debug>:_DEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# Application build; see runner/CMakeLists.txt.
add_subdirectory("runner")

# Fluxora's own loopback exemption helper. It replaces the legacy third-party
# tool and is installed next to the app executable (see the installation
# section below).
add_subdirectory("fluxora_loopback")


# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
include(flutter/generated_plugins.cmake)

# The jni 1.0.3 Windows CMake file applies its delay-load option to an unset
# TARGET_NAME. Bind the option to the actual target so a missing JVM stays an
# optional feature dependency instead of a process-start import.
if(TARGET jni)
  target_link_options(jni PRIVATE "/DELAYLOAD:jvm.dll")
  target_link_libraries(jni delayimp)
endif()

# vclibs 0.1.3 bundles an ARM32 CRT in its ARM64 directory. Resolve the
# Microsoft redist for this compiler and use that same source for every target.
if(NOT MSVC OR NOT MSVC_TOOLSET_VERSION)
  message(FATAL_ERROR "Fluxora requires the Visual Studio MSVC toolset for Windows CRT packaging.")
endif()
if(MSVC_CXX_ARCHITECTURE_ID)
  string(TOLOWER "${MSVC_CXX_ARCHITECTURE_ID}" FLUXORA_MSVC_ARCH)
elseif(MSVC_C_ARCHITECTURE_ID)
  string(TOLOWER "${MSVC_C_ARCHITECTURE_ID}" FLUXORA_MSVC_ARCH)
else()
  message(FATAL_ERROR "Unable to determine the MSVC target architecture for CRT packaging.")
endif()
if(NOT FLUXORA_MSVC_ARCH MATCHES "^(x64|arm64)$")
  message(FATAL_ERROR "Unsupported MSVC target architecture for CRT packaging: ${FLUXORA_MSVC_ARCH}")
endif()

set(FLUXORA_MSVC_CRT_DIR "$ENV{FLUXORA_MSVC_CRT_DIR}")
if(FLUXORA_MSVC_CRT_DIR)
  file(TO_CMAKE_PATH "${FLUXORA_MSVC_CRT_DIR}" FLUXORA_MSVC_CRT_DIR)
else()
  # Local builds use CMake's Visual Studio redistributable discovery.
  set(CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS_SKIP TRUE)
  include(InstallRequiredSystemLibraries)
  set(FLUXORA_MSVC_CRT_DIR "${MSVC_CRT_DIR}")
endif()

string(TOLOWER "${FLUXORA_MSVC_CRT_DIR}" FLUXORA_MSVC_CRT_DIR_LOWER)
# Visual Studio 2026 reports MSVC_TOOLSET_VERSION=145, while its official
# redistributable remains in the VC143 directory selected by the workflow.
set(FLUXORA_MSVC_CRT_SUFFIX "/${FLUXORA_MSVC_ARCH}/microsoft\\.vc143\\.crt")
if(NOT IS_DIRECTORY "${FLUXORA_MSVC_CRT_DIR}" OR
   NOT FLUXORA_MSVC_CRT_DIR_LOWER MATCHES "${FLUXORA_MSVC_CRT_SUFFIX}$")
  message(FATAL_ERROR
    "Microsoft VC143 CRT directory does not match ${FLUXORA_MSVC_ARCH}: ${FLUXORA_MSVC_CRT_DIR}")
endif()

set(FLUXORA_MSVC_CRT_FILE_NAMES
  "msvcp140.dll"
  "vcruntime140.dll"
)
if(FLUXORA_MSVC_ARCH STREQUAL "x64")
  list(APPEND FLUXORA_MSVC_CRT_FILE_NAMES "vcruntime140_1.dll")
endif()
set(FLUXORA_MSVC_CRT_FILES)
foreach(FLUXORA_MSVC_CRT_FILE_NAME IN LISTS FLUXORA_MSVC_CRT_FILE_NAMES)
  list(APPEND FLUXORA_MSVC_CRT_FILES
    "${FLUXORA_MSVC_CRT_DIR}/${FLUXORA_MSVC_CRT_FILE_NAME}")
endforeach()
foreach(FLUXORA_MSVC_CRT_FILE IN LISTS FLUXORA_MSVC_CRT_FILES)
  if(NOT EXISTS "${FLUXORA_MSVC_CRT_FILE}")
    message(FATAL_ERROR "Required Microsoft VC runtime is missing: ${FLUXORA_MSVC_CRT_FILE}")
  endif()
endforeach()

# Keep the plugin itself and its other assets, but never install vclibs' CRT.
set(FLUXORA_PLUGIN_BUNDLED_LIBRARIES)
foreach(FLUXORA_PLUGIN_LIBRARY IN LISTS PLUGIN_BUNDLED_LIBRARIES)
  get_filename_component(FLUXORA_PLUGIN_LIBRARY_NAME "${FLUXORA_PLUGIN_LIBRARY}" NAME)
  string(TOLOWER "${FLUXORA_PLUGIN_LIBRARY_NAME}" FLUXORA_PLUGIN_LIBRARY_NAME_LOWER)
  if(NOT FLUXORA_PLUGIN_LIBRARY_NAME_LOWER MATCHES
     "^(msvcp|vcruntime|concrt|vccorlib|vcamp)140.*\\.dll$")
    list(APPEND FLUXORA_PLUGIN_BUNDLED_LIBRARIES "${FLUXORA_PLUGIN_LIBRARY}")
  endif()
endforeach()


# === Installation ===
# Support files are copied into place next to the executable, so that it can
# run in place. This is done instead of making a separate bundle (as on Linux)
# so that building and running from within Visual Studio will work.
set(BUILD_BUNDLE_DIR "$<TARGET_FILE_DIR:${BINARY_NAME}>")
# Make the "install" step default, as it's required to run.
set(CMAKE_VS_INCLUDE_INSTALL_TO_DEFAULT_BUILD 1)
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "${BUILD_BUNDLE_DIR}" CACHE PATH "..." FORCE)
endif()

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}")

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

# libclash.so
set(CLASH_DIR "../libclash/windows")

# if(CMAKE_SYSTEM_PROCESSOR STREQUAL "ARM64" OR CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64")
# elseif(CMAKE_SYSTEM_PROCESSOR STREQUAL "ARM" OR CMAKE_SYSTEM_PROCESSOR MATCHES "armv[0-9]+")
# elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "x86")
#   set(CLASH_DIR "../libclash/windows/x86")
# endif()

install(PROGRAMS "${CLASH_DIR}/FluxoraCore.exe" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  CONFIGURATIONS Profile;Release
  COMPONENT Runtime)

install(PROGRAMS "${CLASH_DIR}/FluxoraDevCore.exe" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  CONFIGURATIONS Debug
  COMPONENT Runtime)

install(PROGRAMS "${CLASH_DIR}/FluxoraDevHelperService.exe" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  CONFIGURATIONS Debug
  COMPONENT Runtime)

install(PROGRAMS "${CLASH_DIR}/FluxoraHelperService.exe" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  CONFIGURATIONS Profile;Release
  COMPONENT Runtime)

# Fluxora's own loopback exemption helper, installed beside the app executable
# so that tools.dart can launch it from the executable's directory.
#
# The legacy third-party WindowsLoopbackManager.exe was removed in D5.4: nothing
# in the build or the runtime referenced it any more, and its upstream project
# carried no licence. See NOTICE for the historical attribution.
install(TARGETS FluxoraLoopbackManager RUNTIME DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

# GPL-3.0 licence text and attribution notices, installed beside the executable.
#
# Both Windows distribution artifacts package this directory verbatim — the
# portable zip (windows/packaging/exe/package_windows.dart) and the Inno Setup
# installer ([Files] -> "{{SOURCE_DIR}}\*") — so installing them here is what
# makes the licence travel with the binary, as GPLv3 requires.
install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/../LICENSE"
              "${CMAKE_CURRENT_SOURCE_DIR}/../NOTICE"
  DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

if(FLUXORA_PLUGIN_BUNDLED_LIBRARIES)
  install(FILES ${FLUXORA_PLUGIN_BUNDLED_LIBRARIES}
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()

# Bundle only the app's VC runtime import closure from the selected redist.
install(FILES ${FLUXORA_MSVC_CRT_FILES}
  DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

# Flutter native assets (for example, sqlite3.dll) are produced under the
# platform-specific build/native_assets directory and must ship beside the app.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/windows/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
  DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  CONFIGURATIONS Profile;Release
  COMPONENT Runtime)
