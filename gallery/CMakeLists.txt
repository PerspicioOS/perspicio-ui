# Perspicio UI Gallery (pacote perspicio-ui-gallery; não é dependência de nenhum app)
qt_add_executable(perspicio-ui-gallery main.cpp)

qt_add_qml_module(perspicio-ui-gallery
    URI PerspicioGallery
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/Page.qml
        qml/GallerySection.qml
        qml/Caption.qml
        qml/Swatch.qml
        qml/ButtonsPage.qml
        qml/FieldsPage.qml
        qml/MenusPage.qml
        qml/DialogsPage.qml
        qml/FileDialogPage.qml
        qml/StructurePage.qml
        qml/TypographyPage.qml
        qml/ColorsPage.qml
        qml/ShapesPage.qml
        qml/MotionPage.qml
        qml/ProposalsPage.qml
        qml/ProposalCheckBox.qml
        qml/ProposalSwitch.qml
        qml/ProposalToolTip.qml
        qml/ProposalMessageDialog.qml
    RESOURCES
        perspicio-ui-gallery.svg
)

target_link_libraries(perspicio-ui-gallery PRIVATE
    Qt6::Core Qt6::Gui Qt6::Qml Qt6::Quick Qt6::QuickControls2)
target_compile_definitions(perspicio-ui-gallery PRIVATE GALLERY_VERSION="${PROJECT_VERSION}")
# Na pasta de compilação, a Gallery acha o módulo Perspicio.UI recém-compilado
add_dependencies(perspicio-ui-gallery perspicioui)

install(TARGETS perspicio-ui-gallery RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
install(FILES perspicio-ui-gallery.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES perspicio-ui-gallery.svg DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
