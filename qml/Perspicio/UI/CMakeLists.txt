# Módulo QML Perspicio.UI (import Perspicio.UI)
set(PUI_SRC ${PROJECT_SOURCE_DIR}/src)

set_source_files_properties(theme/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
# Peças internas do PFileDialog: não ficam visíveis para os apps
set_source_files_properties(
    dialogs/filedialog/FileDialogIcon.qml
    dialogs/filedialog/FileDialogIconButton.qml
    dialogs/filedialog/FileDialogChoice.qml
    PROPERTIES QT_QML_INTERNAL_TYPE TRUE)

# O próprio plugin é a biblioteca do módulo (um único .so instalado, sem soname público):
# nenhum app liga diretamente com ele, todos usam "import Perspicio.UI".
qt_add_qml_module(perspicioui
    URI Perspicio.UI
    VERSION 0.1
    OUTPUT_DIRECTORY ${CMAKE_BINARY_DIR}/qml/Perspicio/UI
    PLUGIN_TARGET perspicioui
    CLASS_NAME PerspicioUIPlugin
    # Plugin próprio (src/plugin.cpp): registra também o provedor de ícones "perspicio-icon"
    NO_GENERATE_PLUGIN_SOURCE
    NO_PLUGIN_OPTIONAL
    SOURCES
        ${PUI_SRC}/plugin.cpp
        ${PUI_SRC}/iconprovider.h ${PUI_SRC}/iconprovider.cpp
        ${PUI_SRC}/filelisting.h ${PUI_SRC}/filelisting.cpp
        ${PUI_SRC}/filedialogmodel.h ${PUI_SRC}/filedialogmodel.cpp
        ${PUI_SRC}/windowblur.h ${PUI_SRC}/windowblur.cpp
        ${PUI_SRC}/roundedregion.h ${PUI_SRC}/roundedregion.cpp
        ${PUI_SRC}/systempreferences.h ${PUI_SRC}/systempreferences.cpp
    QML_FILES
        theme/Theme.qml
        controls/FocusRing.qml
        controls/PillButton.qml
        controls/ToolbarButton.qml
        controls/GlassSlider.qml
        controls/GlassTextField.qml
        controls/SearchField.qml
        controls/GlassProgressBar.qml
        controls/ProgressCard.qml
        controls/Toast.qml
        windows/GlassWindow.qml
        windows/TitleBar.qml
        windows/WindowControls.qml
        windows/WindowControlButton.qml
        windows/ResizeHandles.qml
        menus/GlassMenu.qml
        menus/GlassMenuItem.qml
        menus/GlassMenuSeparator.qml
        dialogs/GlassDialog.qml
        dialogs/ConfirmDialog.qml
        dialogs/TextInputDialog.qml
        dialogs/AboutDialog.qml
        dialogs/PFileDialog.qml
        dialogs/filedialog/FileDialogIcon.qml
        dialogs/filedialog/FileDialogIconButton.qml
        dialogs/filedialog/FileDialogChoice.qml
        layouts/Sidebar.qml
        layouts/SidebarItem.qml
        layouts/SidebarSection.qml
        layouts/GlassPanel.qml
        layouts/Separator.qml
        layouts/EmptyState.qml
)

target_include_directories(perspicioui PRIVATE ${PUI_SRC})
target_link_libraries(perspicioui PRIVATE
    Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickControls2)
target_compile_definitions(perspicioui PRIVATE PERSPICIO_UI_VERSION="${PROJECT_VERSION}")

if(NOT PERSPICIO_UI_BLUR STREQUAL "OFF")
    if(PERSPICIO_UI_BLUR STREQUAL "ON")
        find_package(KF6WindowSystem REQUIRED)
    else()
        find_package(KF6WindowSystem QUIET)
    endif()
    if(KF6WindowSystem_FOUND)
        target_link_libraries(perspicioui PRIVATE KF6::WindowSystem)
        target_compile_definitions(perspicioui PRIVATE HAVE_KWINDOWSYSTEM)
        message(STATUS "Perspicio UI: desfoque de fundo ATIVADO (KF6WindowSystem)")
        # No pacote oficial (BLUR=ON), garante commits sem buffer no backend software
        # do Wayland; em AUTO, mantém a compilação opcional em outros ambientes.
        if(PERSPICIO_UI_BLUR STREQUAL "ON")
            find_package(KWayland 6.3 REQUIRED)
        else()
            find_package(KWayland 6.3 QUIET)
        endif()
        if(KWayland_FOUND)
            target_link_libraries(perspicioui PRIVATE Plasma::KWaylandClient)
            target_compile_definitions(perspicioui PRIVATE HAVE_KWAYLAND)
        else()
            message(STATUS "Perspicio UI: KWayland indisponível (commit software explícito desativado)")
        endif()
    else()
        message(STATUS "Perspicio UI: KF6WindowSystem não encontrado, desfoque de fundo DESLIGADO")
    endif()
endif()

# ---------- Instalação ----------
# Por isso não existe pacote -dev nesta versão.
set(PUI_QML_DEST ${PERSPICIO_UI_QML_INSTALL_DIR}/Perspicio/UI)
install(TARGETS perspicioui
        LIBRARY DESTINATION ${PUI_QML_DEST})
install(FILES
        ${CMAKE_BINARY_DIR}/qml/Perspicio/UI/qmldir
        ${CMAKE_BINARY_DIR}/qml/Perspicio/UI/perspicioui.qmltypes
        DESTINATION ${PUI_QML_DEST})
# Fontes QML instaladas junto, para ferramentas (qmlls, qmllint) e para consulta
install(DIRECTORY theme controls windows menus dialogs layouts
        DESTINATION ${PUI_QML_DEST}
        FILES_MATCHING PATTERN "*.qml")
