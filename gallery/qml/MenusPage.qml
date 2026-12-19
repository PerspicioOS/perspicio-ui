import QtQuick
import Perspicio.UI

Page {
    GallerySection {
        title: qsTr("Menu suspenso")
        note: qsTr("GlassMenu aberto a partir de um botão. Largura 230, raio 14, itens de 36 com raio 9.")
        ToolbarButton {
            id: moreButton
            glyph: "⋯"
            accessibleName: qsTr("Mais opções")
            onClicked: dropdown.popup(moreButton, 0, moreButton.height + 6)
        }
    }
    GallerySection {
        title: qsTr("Menu de contexto e submenu")
        note: qsTr("Clique com o botão direito na área abaixo. O submenu é um GlassMenu dentro de outro.")
        Rectangle {
            width: parent.width
            height: 140
            radius: Theme.dialogRadius
            color: Theme.fieldBg
            Text {
                anchors.centerIn: parent
                text: qsTr("Clique com o botão direito aqui")
                color: Theme.subtext
                font.pixelSize: Theme.fontBody
            }
            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: context.popup()
            }
        }
    }

    GlassMenu {
        id: dropdown
        GlassMenuItem { text: qsTr("Definir como padrão") }
        GlassMenuItem { text: qsTr("Abrir pasta") }
        GlassMenuSeparator {}
        GlassMenuItem { text: qsTr("Sobre") }
    }
    GlassMenu {
        id: context
        GlassMenuItem { text: qsTr("Abrir") }
        GlassMenu {
            title: qsTr("Abrir com")
            GlassMenuItem { text: qsTr("Editor de texto") }
            GlassMenuItem { text: qsTr("Outro aplicativo…") }
        }
        GlassMenuSeparator {}
        GlassMenuItem { text: qsTr("Copiar") }
        GlassMenuItem { text: qsTr("Colar"); enabled: false }
        GlassMenuItem { text: qsTr("Item escondido"); visible: false }
        GlassMenuSeparator {}
        GlassMenuItem { text: qsTr("Mover para a lixeira") }
    }
}
