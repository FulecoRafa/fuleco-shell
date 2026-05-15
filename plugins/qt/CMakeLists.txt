cmake_minimum_required(VERSION 3.19)
project(fuleco-qt-plugin VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

find_package(Qt6 REQUIRED COMPONENTS
    Core
    Gui
    Quick
    Qml
)

qt_add_library(fuleco-qt-plugin SHARED
    src/plugin.cpp
    src/plugin.hpp
)

# Expose as a QML module: import FulecoPlugin
qt_add_qml_module(fuleco-qt-plugin
    URI     FulecoPlugin
    VERSION 1.0
    QML_FILES
        # Add .qml files here when ready
)

target_link_libraries(fuleco-qt-plugin PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Quick
    Qt6::Qml
)

install(TARGETS fuleco-qt-plugin
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
)
