import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Perspicio UI Gallery: vitrine e bancada de testes visuais da biblioteca.
GlassWindow {
    id: win

    property int page: 0
    readonly property var pages: [
        { name: qsTr("Botões"),               file: "ButtonsPage.qml" },
        { name: qsTr("Campos e progresso"),   file: "FieldsPage.qml" },
        { name: qsTr("Menus"),                file: "MenusPage.qml" },
        { name: qsTr("Caixas de diálogo"),    file: "DialogsPage.qml" },
        { name: qsTr("Seletor de arquivos"),  file: "FileDialogPage.qml" },
        { name: qsTr("Estrutura"),            file: "StructurePage.qml" },
        { name: qsTr("Tipografia"),           file: "TypographyPage.qml" },
        { name: qsTr("Cores e estados"),      file: "ColorsPage.qml" },
        { name: qsTr("Formas e transparência"), file: "ShapesPage.qml" },
        { name: qsTr("Animações"),            file: "MotionPage.qml" },
        { name: qsTr("Propostas (0.1.0)"),    file: "ProposalsPage.qml" }
    ]

    visible: true
    width: 1120
    height: 740
    minimumWidth: 760
    minimumHeight: 480
    title: "Perspicio UI Gallery"

    Shortcut { sequences: ["Ctrl+Q", "Ctrl+W"]; onActivated: win.close() }
    Shortcut { sequences: ["Ctrl+PgDown"]; onActivated: win.page = (win.page + 1) % win.pages.length }
    Shortcut { sequences: ["Ctrl+PgUp"]; onActivated: win.page = (win.page + win.pages.length - 1) % win.pages.length }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Sidebar {
            title: "Perspicio UI"
            cornerRadius: win.innerCornerRadius
            Layout.preferredWidth: Theme.sidebarWidth
            Layout.fillHeight: true

            Repeater {
                model: win.pages
                SidebarItem {
                    required property var modelData
                    required property int index
                    text: modelData.name
                    current: win.page === index
                    onClicked: win.page = index
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            TitleBar {
                Text {
                    Layout.leftMargin: 4
                    Layout.fillWidth: true
                    text: win.pages[win.page].name
                    color: Theme.text
                    font.pixelSize: Theme.fontTitle
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Repeater {
                    model: [ { id: "system", name: qsTr("Sistema") },
                             { id: "light", name: qsTr("Claro") },
                             { id: "dark", name: qsTr("Escuro") } ]
                    PillButton {
                        required property var modelData
                        text: modelData.name
                        primary: Theme.scheme === modelData.id
                        implicitHeight: 30
                        onClicked: Theme.scheme = modelData.id
                    }
                }
            }

            Loader {
                Layout.fillWidth: true
                Layout.fillHeight: true
                source: win.pages[win.page].file
            }
        }
    }

    Component.onCompleted: {
        // Atalho para capturas de tela automáticas: PUI_GALLERY_PAGE=n
        if (typeof startPage !== "undefined" && startPage >= 0) win.page = startPage
        if (typeof startScheme !== "undefined" && startScheme !== "") Theme.scheme = startScheme
    }
}
