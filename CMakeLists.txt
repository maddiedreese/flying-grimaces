# CMakeLists.txt for Flying Grimaces (standalone Mac app)
#
# Build (from this directory):
#   mkdir build
#   cd build
#   cmake .. -DCMAKE_TOOLCHAIN_FILE=$HOME/Retro68-build/toolchain/powerpc-apple-macos/cmake/retro68.toolchain.cmake
#   make
#
# Output: build/FlyingGrimaces.bin (MacBinary, transferable to the iMac G3)

cmake_minimum_required(VERSION 3.5)
project(FlyingGrimaces)

add_application(FlyingGrimaces
    flying_grimaces.c
)

# Smaller binary: drop unused code, strip debug names
set_target_properties(FlyingGrimaces PROPERTIES COMPILE_OPTIONS -ffunction-sections)
if(CMAKE_SYSTEM_NAME MATCHES Retro68)
    set_target_properties(FlyingGrimaces PROPERTIES LINK_FLAGS "-Wl,-gc-sections -Wl,--mac-strip-macsbug")
else()
    set_target_properties(FlyingGrimaces PROPERTIES LINK_FLAGS "-Wl,-gc-sections")
endif()
