find_package(Qt6 REQUIRED COMPONENTS Test QuickTest)

# C++: região arredondada e leitura do kdeglobals
add_executable(tst_native tst_native.cpp
    ${PROJECT_SOURCE_DIR}/src/roundedregion.cpp
    ${PROJECT_SOURCE_DIR}/src/systempreferences.cpp)
target_include_directories(tst_native PRIVATE ${PROJECT_SOURCE_DIR}/src)
target_link_libraries(tst_native PRIVATE Qt6::Core Qt6::Gui Qt6::Test)
add_test(NAME native COMMAND tst_native)

# C++: envio da região de desfoque ao KWin (com o KWindowEffects simulado em tests/fake)
add_executable(tst_blur tst_blur.cpp
    ${PROJECT_SOURCE_DIR}/src/windowblur.cpp
    ${PROJECT_SOURCE_DIR}/src/roundedregion.cpp)
target_include_directories(tst_blur PRIVATE ${PROJECT_SOURCE_DIR}/src ${CMAKE_CURRENT_SOURCE_DIR}/fake)
target_compile_definitions(tst_blur PRIVATE HAVE_KWINDOWSYSTEM)
target_link_libraries(tst_blur PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::Test)
add_test(NAME blur COMMAND tst_blur)
set_tests_properties(blur PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software")

# C++: leitura de pastas, modelo e ícones do PFileDialog
add_executable(tst_filedialog tst_filedialog.cpp
    ${PROJECT_SOURCE_DIR}/src/filelisting.cpp
    ${PROJECT_SOURCE_DIR}/src/filedialogmodel.cpp
    ${PROJECT_SOURCE_DIR}/src/iconprovider.cpp)
target_include_directories(tst_filedialog PRIVATE ${PROJECT_SOURCE_DIR}/src)
# Atrasos artificiais de disco: só nesta compilação de teste, nunca no módulo distribuído
target_compile_definitions(tst_filedialog PRIVATE PERSPICIO_UI_TEST_HOOKS)
target_link_libraries(tst_filedialog PRIVATE Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::Test)
add_test(NAME filedialog COMMAND tst_filedialog)
set_tests_properties(filedialog PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen" TIMEOUT 120)

# QML: valores do tema e comportamento dos componentes
add_executable(tst_quick tst_quick.cpp)
target_link_libraries(tst_quick PRIVATE Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::QuickTest)
target_compile_definitions(tst_quick PRIVATE
    QUICK_TEST_SOURCE_DIR="${CMAKE_CURRENT_SOURCE_DIR}/qml"
    PUI_BUILD_QML_DIR="${CMAKE_BINARY_DIR}/qml")
add_dependencies(tst_quick perspicioui)
add_test(NAME quick COMMAND tst_quick)
set_tests_properties(quick PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QUICK_BACKEND=software")

# O módulo distribuído não pode conter os mecanismos de simulação de disco lento
add_test(NAME no_test_hooks_in_runtime
         COMMAND ${CMAKE_COMMAND} -DPLUGIN=$<TARGET_FILE:perspicioui>
                 -P ${CMAKE_CURRENT_SOURCE_DIR}/check_no_test_hooks.cmake)
