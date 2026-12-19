import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Um app completo do Perspicio OS em ~60 linhas: janela de vidro, barra lateral, barra de
// título, estado vazio, menu, confirmação e aviso.
GlassWindow {
    id: win
    visible: true
    width: 900
    height: 600
    minimumWidth: 520
    minimumHeight: 380
    title: "Olá Perspicio"

    property string place: qsTr("Início")

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Sidebar {
            title: "Olá"
            cornerRadius: win.innerCornerRadius     // cantos acompanham a janela
            Layout.preferredWidth: Theme.sidebarWidth
            Layout.fillHeight: true

            SidebarItem { text: qsTr("Início");    current: win.place === text; onClicked: win.place = text }
            SidebarItem { text: qsTr("Favoritos"); current: win.place === text; onClicked: win.place = text }
            SidebarSection { text: qsTr("Outros") }
            SidebarItem { text: qsTr("Lixeira");   current: win.place === text; onClicked: win.place = text }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            TitleBar {
                Text {
                    Layout.fillWidth: true
                    text: win.place
                    color: Theme.text
                    font.pixelSize: Theme.fontTitle
                    font.weight: Font.DemiBold
                }
                SearchField { placeholderText: qsTr("Buscar") }
                ToolbarButton {
                    id: more
                    glyph: "⋯"
                    accessibleName: qsTr("Mais opções")
                    onClicked: menu.popup(more, 0, more.height + 6)
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                EmptyState {
                    anchors.fill: parent
                    title: qsTr("Nada por aqui ainda")
                    message: qsTr("Este é um app de exemplo do Perspicio UI.")
                    actionText: qsTr("Mostrar um aviso")
                    onActionTriggered: toast.show(qsTr("Olá! Tudo funcionando."))
                }
                Toast {
                    id: toast
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 20
                }
            }
        }
    }

    GlassMenu {
        id: menu
        GlassMenuItem { text: qsTr("Esvaziar lixeira…"); onTriggered: confirm.openWith(
            qsTr("Esvaziar a lixeira?"), qsTr("Os itens serão apagados para sempre."), qsTr("Esvaziar")) }
        GlassMenuSeparator {}
        GlassMenuItem { text: qsTr("Sobre"); onTriggered: about.open() }
    }
    ConfirmDialog { id: confirm; onConfirmed: toast.show(qsTr("Lixeira esvaziada.")) }
    AboutDialog {
        id: about
        appName: "Olá Perspicio"
        version: "0.1.0"
        description: qsTr("Exemplo de uso do Perspicio UI")
        details: qsTr("Sem anúncios, sem rastreamento, funciona sem internet.")
    }
}
