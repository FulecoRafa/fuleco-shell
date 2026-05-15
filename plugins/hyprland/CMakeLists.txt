cmake_minimum_required(VERSION 3.19)
project(fuleco-hypr-plugin VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

# Hyprland plugin API — expects HYPRLAND_HEADERS to point to the Hyprland source tree
# or a system-installed hyprland-headers package.
if(DEFINED ENV{HYPRLAND_HEADERS})
    set(HYPRLAND_HEADERS $ENV{HYPRLAND_HEADERS})
else()
    # Arch: hyprland-headers is at /usr/include/hyprland
    set(HYPRLAND_HEADERS /usr/include/hyprland)
endif()

find_package(PkgConfig REQUIRED)
pkg_check_modules(HYPRLAND_DEPS REQUIRED
    wayland-server
    xkbcommon
    cairo
    pango
    pangocairo
)

add_library(fuleco-hypr-plugin MODULE
    src/main.cpp
)

target_include_directories(fuleco-hypr-plugin PRIVATE
    ${HYPRLAND_HEADERS}
    ${HYPRLAND_HEADERS}/protocols
    ${HYPRLAND_DEPS_INCLUDE_DIRS}
)

target_link_libraries(fuleco-hypr-plugin PRIVATE
    ${HYPRLAND_DEPS_LIBRARIES}
)

target_compile_options(fuleco-hypr-plugin PRIVATE
    -Wall -Wextra
    ${HYPRLAND_DEPS_CFLAGS_OTHER}
)

# Install to hyprland plugin dir
install(TARGETS fuleco-hypr-plugin
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}/hyprland/plugins
)
