import QtQuick
import QtQuick.Layouts
import Perspicio.UI

Page {
    GallerySection {
        title: "TitleBar"
        note: qsTr("Barra superior de 56 px integrada à janela: arrasta, clique duplo maximiza e termina nos botões de janela.")
        Rectangle {
            width: parent.width
            height: Theme.toolbarHeight
            radius: Theme.itemRadius
            color: Theme.windowBg
            border.color: Theme.border
            TitleBar {
                anchors.fill: parent
                ToolbarButton { glyph: "‹" }
                ToolbarButton { glyph: "›"; enabled: false }
                ToolbarButton { glyph: "↑" }
                Text { Layout.leftMargin: 8; Layout.fillWidth: true; text: qsTr("Documentos"); color: Theme.text
                       font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold }
                SearchField { placeholderText: qsTr("Buscar nesta pasta") }
            }
        }
    }
    GallerySection {
        title: "Sidebar · SidebarItem · SidebarSection"
        note: qsTr("Barra lateral de 220 px: itens de 38 com raio 10, item atual destacado, título de grupo em 12 negrito. dropHighlight mostra onde algo vai ser solto.")
        Sidebar {
            width: Theme.sidebarWidth
            height: 300
            title: "Fine"
            SidebarItem { text: qsTr("Pasta pessoal"); current: true }
            SidebarItem { text: qsTr("Documentos") }
            SidebarItem { text: qsTr("Imagens"); dropHighlight: true }
            SidebarSection { text: qsTr("Dispositivos") }
            SidebarItem {
                text: qsTr("Pendrive")
                rightMargin: 6
                Rectangle {
                    width: 26; height: 26; radius: 13
                    color: Theme.hover
                    Text { anchors.centerIn: parent; text: "⏏"; color: Theme.text; font.pixelSize: 13 }
                }
            }
        }
    }
    GallerySection {
        title: "GlassPanel · Separator"
        note: qsTr("Superfície flutuante (raio 20) e linhas de separação. Em formato de pílula: radius = altura / 2, como a barra flutuante do Iris.")
        Row {
            spacing: 16
            GlassPanel {
                width: 260; height: 120
                Text { x: 18; y: 14; text: qsTr("Informações"); color: Theme.text; font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold }
                Separator { x: 18; y: 50; width: 224 }
                Caption { x: 18; y: 64; text: qsTr("Painel flutuante") }
            }
            GlassPanel {
                width: bar.implicitWidth + 20; height: 50; radius: 25
                Row {
                    id: bar
                    anchors.centerIn: parent
                    spacing: 2
                    ToolbarButton { glyph: "‹" }
                    ToolbarButton { glyph: "›" }
                    Separator { vertical: true; anchors.verticalCenter: parent.verticalCenter }
                    ToolbarButton { glyph: "−" }
                    ToolbarButton { glyph: "+" }
                }
            }
        }
    }
    GallerySection {
        title: "Toast"
        note: qsTr("Aviso curto que some sozinho em 4,5 s.")
        Item {
            width: parent.width; height: 60
            PillButton { text: qsTr("Mostrar aviso"); onClicked: toast.show(qsTr("Não foi possível abrir a pasta.")) }
            Toast { id: toast; x: 180; maxWidth: 500 }
        }
    }
    GallerySection {
        title: "EmptyState"
        note: qsTr("Completo (modelo do Iris) e só texto (modelo do Fine).")
        Row {
            spacing: 16
            GlassPanel {
                width: 360; height: 260
                EmptyState {
                    anchors.fill: parent
                    iconSource: galleryIcon
                    title: qsTr("Nenhuma imagem aberta")
                    message: qsTr("Abra uma imagem ou arraste uma para cá.")
                    actionText: qsTr("Abrir imagem…")
                }
            }
            GlassPanel {
                width: 260; height: 260
                EmptyState { anchors.fill: parent; message: qsTr("Esta pasta está vazia") }
            }
        }
    }
}
