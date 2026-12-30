# Alice: Madness Returns as an iPhone app bundle, build/alice.app.
#
#   cmake -S ios-app -B build -G Ninja -DCMAKE_SYSTEM_NAME=iOS -DCMAKE_OSX_SYSROOT=iphoneos \
#     -DCMAKE_OSX_ARCHITECTURES=arm64 -DCMAKE_OSX_DEPLOYMENT_TARGET=26.0 -DCMAKE_BUILD_TYPE=Release \
#     -DREXGLUE_SDK=... -DREXGLUE_IOS_SOURCE=... -DALICE_METAL_DRIVER=... -DALICE_RUNTIME_LICENSES=...
#
# Targets: alice_app (the port's own code; quick, build it first), alice_remoteio (the audio
# driver), alice_ios_cpu (the translated game; long) and alice (the bundle).
cmake_minimum_required(VERSION 3.25)

set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)
project(alice LANGUAGES CXX OBJCXX)

set(REXGLUE_SDK "" CACHE PATH "The unpacked ReXGlue 0.13.1 SDK for the Mac (folder mac-arm64)")
set(REXGLUE_IOS_SOURCE "" CACHE PATH "rexglue-source of the iOS runtime package")
set(ALICE_METAL_DRIVER "" CACHE FILEPATH "librexgpu-xenos-metal.dylib of the iOS runtime package")
set(ALICE_RUNTIME_LICENSES "" CACHE PATH "licenses folder of the iOS runtime package")
# Saved games belong to the identifier: a build with another one starts without them. Choose your
# own and keep it (tools/build_ios.sh: BUNDLE_ID=...).
set(ALICE_BUNDLE_IDENTIFIER "io.github.aadesousa.alicemr"
    CACHE STRING "Bundle identifier of the app"
)

set(alice_runtime_libraries "${REXGLUE_IOS_SOURCE}/out/ios-arm64")
foreach (
  needed IN
  ITEMS "REXGLUE_SDK|${REXGLUE_SDK}/include/rex/ppc/context.h"
        "REXGLUE_IOS_SOURCE|${alice_runtime_libraries}/librexbase.dylib"
        "REXGLUE_IOS_SOURCE|${REXGLUE_IOS_SOURCE}/thirdparty/sdl3/include/SDL3/SDL_main.h"
        "ALICE_METAL_DRIVER|${ALICE_METAL_DRIVER}"
        "ALICE_RUNTIME_LICENSES|${ALICE_RUNTIME_LICENSES}/LICENSE"
)
  string(REPLACE "|" ";" needed "${needed}")
  list(GET needed 0 variable)
  list(GET needed 1 file)
  if (NOT EXISTS "${file}" OR IS_DIRECTORY "${file}")
    message(FATAL_ERROR "${variable} is not set or wrong: there is no file '${file}'")
  endif ()
endforeach ()

# The translated game: target alice_ios_cpu, and the variable ALICE_GENERATED_DIR.
add_subdirectory(../ios-cpu ios-cpu)

# Libraries of the runtime that the program uses symbols of ...
set(alice_linked rexbase rexppc rexapp rexkernel rexxam rexxbdm SDL3.0 rexgpu-xenos-vulkan)
# ... and those the runtime opens by name when it starts. All of them go into the bundle.
set(alice_opened_by_name rexfilesystem rexhid rexapu rexui rexgpu rexapu-sdl3 rexhid-sdl3
                         rexui-sdl3
)
set(alice_link_files "")
set(alice_bundled_libraries "${ALICE_METAL_DRIVER}")
foreach (name IN LISTS alice_linked alice_opened_by_name)
  set(file "${alice_runtime_libraries}/lib${name}.dylib")
  if (NOT EXISTS "${file}")
    message(FATAL_ERROR "The runtime package lacks ${file}")
  endif ()
  list(APPEND alice_bundled_libraries "${file}")
  if (name IN_LIST alice_linked)
    list(APPEND alice_link_files "${file}")
  endif ()
endforeach ()

# What ReXGlue's headers need from every file that includes them here. The runtime package's
# headers come before the SDK's: its native_window.h knows the UIKit window.
function (alice_uses_rexglue target)
  set_target_properties(
    ${target}
    PROPERTIES CXX_STANDARD 23
               CXX_STANDARD_REQUIRED ON
               CXX_EXTENSIONS OFF
               OBJCXX_STANDARD 23
               OBJCXX_STANDARD_REQUIRED ON
               OBJCXX_EXTENSIONS OFF
  )
  target_include_directories(
    ${target} SYSTEM PRIVATE "${REXGLUE_IOS_SOURCE}/include" "${REXGLUE_SDK}/include"
  )
  target_compile_definitions(${target} PRIVATE REX_PHYSICAL_OFFSET_IN_CODE=1)
  target_compile_options(
    ${target} PRIVATE -Wall -Wextra -fexperimental-library -fno-char8_t
                      $<$<COMPILE_LANGUAGE:OBJCXX>:-fobjc-arc>
  )
endfunction ()

# The port's own code, apart from the bundle so that it compiles (and fails) in a minute.
add_library(
  alice_app OBJECT
  main.mm
  start_screen.mm
  overlay_view.mm
  menu_list.mm
  controllers.mm
  vibration.mm
  gpu_hold.mm
  disc_check.cpp
  ../game_fixes.cpp
)
alice_uses_rexglue(alice_app)
target_include_directories(
  alice_app PRIVATE "${ALICE_GENERATED_DIR}" "${CMAKE_CURRENT_SOURCE_DIR}/.."
                    "${REXGLUE_IOS_SOURCE}/thirdparty/sdl3/include"
)

# The audio driver, a library of its own that the runtime opens by name.
add_library(alice_remoteio SHARED remoteio.mm)
alice_uses_rexglue(alice_remoteio)
set_target_properties(
  alice_remoteio
  PROPERTIES OUTPUT_NAME rexapu-remoteio
             CXX_VISIBILITY_PRESET hidden
             OBJCXX_VISIBILITY_PRESET hidden
             BUILD_WITH_INSTALL_RPATH ON
             INSTALL_RPATH "@loader_path"
)
target_link_options(alice_remoteio PRIVATE -fexperimental-library)
target_link_libraries(
  alice_remoteio PRIVATE "${alice_runtime_libraries}/librexbase.dylib" objc
                         "-framework Foundation" "-framework AVFoundation" "-framework AudioToolbox"
)

# The bundle.
add_executable(alice MACOSX_BUNDLE $<TARGET_OBJECTS:alice_app> $<TARGET_OBJECTS:alice_ios_cpu>)
set_target_properties(
  alice
  PROPERTIES LINKER_LANGUAGE CXX
             MACOSX_BUNDLE_INFO_PLIST "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in"
             MACOSX_BUNDLE_GUI_IDENTIFIER "${ALICE_BUNDLE_IDENTIFIER}"
             BUILD_WITH_INSTALL_RPATH ON
             INSTALL_RPATH "@executable_path/Frameworks"
)
target_link_options(alice PRIVATE -fexperimental-library)
target_link_libraries(
  alice
  PRIVATE ${alice_link_files}
          objc
          "-framework Foundation"
          "-framework UIKit"
          "-framework CoreGraphics"
          "-framework QuartzCore"
          "-framework GameController"
          "-framework CoreHaptics"
)
add_dependencies(alice alice_remoteio)

# What the bundle holds besides the program. The steps run after every link; listing the inputs
# as link dependencies makes a change to any of them link, and so copy, again.
file(GLOB alice_icons CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/icons/*.png")
file(GLOB_RECURSE alice_license_files CONFIGURE_DEPENDS "${ALICE_RUNTIME_LICENSES}/*"
     "${CMAKE_CURRENT_SOURCE_DIR}/../third-party/*"
)
set_property(
  TARGET alice
  APPEND
  PROPERTY LINK_DEPENDS ${alice_bundled_libraries} $<TARGET_FILE:alice_remoteio> ${alice_icons}
           ${alice_license_files}
)
set_property(
  DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/Info.plist.in"
)
set(alice_bundle "$<TARGET_BUNDLE_CONTENT_DIR:alice>")
add_custom_command(
  TARGET alice
  POST_BUILD
  COMMAND ${CMAKE_COMMAND} -E rm -rf "${alice_bundle}/Frameworks" "${alice_bundle}/Licenses"
  COMMAND ${CMAKE_COMMAND} -E make_directory "${alice_bundle}/Frameworks"
  COMMAND ${CMAKE_COMMAND} -E copy ${alice_bundled_libraries} $<TARGET_FILE:alice_remoteio>
          "${alice_bundle}/Frameworks"
  COMMAND ${CMAKE_COMMAND} -E copy ${alice_icons} "${alice_bundle}"
  COMMAND ${CMAKE_COMMAND} -E copy_directory "${ALICE_RUNTIME_LICENSES}" "${alice_bundle}/Licenses"
  COMMAND ${CMAKE_COMMAND} -E copy_directory "${CMAKE_CURRENT_SOURCE_DIR}/../third-party"
          "${alice_bundle}/Licenses"
  COMMENT "Filling alice.app: libraries, icons, licences"
  VERBATIM
)
