# Exemplo mínimo de app que usa o Perspicio UI instalado no sistema.
# Compilar:  cmake -S . -B build && cmake --build build && ./build/ola-perspicio
cmake_minimum_required(VERSION 3.21)
project(OlaPerspicio VERSION 0.1.0 LANGUAGES CXX)

find_package(Qt6 6.7 REQUIRED COMPONENTS Gui Qml Quick QuickControls2)
qt_standard_project_setup(REQUIRES 6.7)

qt_add_executable(ola-perspicio main.cpp)
qt_add_qml_module(ola-perspicio
    URI OlaPerspicio
    VERSION 1.0
    QML_FILES Main.qml
)
target_link_libraries(ola-perspicio PRIVATE Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickControls2)
