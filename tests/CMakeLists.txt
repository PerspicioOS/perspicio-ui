find_package(Qt6 REQUIRED COMPONENTS Test QuickTest)

# C++: região arredondada e leitura do kdeglobals
add_executable(tst_native tst_native.cpp
    ${PROJECT_SOURCE_DIR}/src/roundedregion.cpp
    ${PROJECT_SOURCE_DIR}/src/systempreferences.cpp)
target_include_directories(tst_native PRIVATE ${PROJECT_SOURCE_DIR}/src)
target_link_libraries(tst_native PRIVATE Qt6::Core Qt6::Gui Qt6::Test)
add_test(NAME native COMMAND tst_native)

# QML: valores do tema e comportamento dos componentes
add_executable(tst_quick tst_quick.cpp)
target_link_libraries(tst_quick PRIVATE Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::QuickTest)
target_compile_definitions(tst_quick PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml"
    PUI_BUILD_QML_DIR="${CMAKE_BINARY_DIR}/qml")
add_dependencies(tst_quick perspicioui)
add_test(NAME quick COMMAND tst_quick)
set_tests_properties(quick PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software")
