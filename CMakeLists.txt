cmake_minimum_required(VERSION 3.21)
project(PerspicioUI VERSION 0.1.0 LANGUAGES CXX
        DESCRIPTION "Perspicio UI - biblioteca oficial de interfaces do Perspicio OS")

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.7 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2)
include(GNUInstallDirs)
qt_standard_project_setup(REQUIRES 6.7)

option(PERSPICIO_UI_BUILD_GALLERY "Compilar o Perspicio UI Gallery" ON)
option(PERSPICIO_UI_BUILD_TESTS "Compilar os testes automatizados" ON)

# Desfoque do fundo (KDE). AUTO = usa se encontrar, ON = exige, OFF = desliga
set(PERSPICIO_UI_BLUR AUTO CACHE STRING "Desfoque do fundo via KWindowSystem: AUTO, ON ou OFF")

# Pasta dos módulos QML do sistema (Debian: lib/<multiarch>/qt6/qml), relativa ao prefixo
set(PERSPICIO_UI_QML_INSTALL_DIR "${QT6_INSTALL_QML}" CACHE STRING
    "Onde instalar o módulo Perspicio.UI (relativo a CMAKE_INSTALL_PREFIX)")

# Todos os módulos QML compilados vão para build/qml, para a Gallery e os testes acharem
set(QML_IMPORT_PATH "${CMAKE_BINARY_DIR}/qml" CACHE STRING "" FORCE)

add_subdirectory(qml/Perspicio/UI)

if(PERSPICIO_UI_BUILD_GALLERY)
    add_subdirectory(gallery)
endif()

if(PERSPICIO_UI_BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()
