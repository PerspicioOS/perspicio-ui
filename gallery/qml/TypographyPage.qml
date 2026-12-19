import QtQuick
import Perspicio.UI

Page {
    GallerySection {
        title: qsTr("Escala tipográfica")
        note: qsTr("Fonte do sistema, sem família própria. Tamanhos em pixels lógicos (acompanham a escala da tela).")
        Column {
            spacing: 14
            Repeater {
                model: [
                    { size: Theme.fontHeader,  bold: true,  token: "fontHeader · 20 DemiBold", use: qsTr("Nome do app na barra lateral") },
                    { size: Theme.fontTitle,   bold: true,  token: "fontTitle · 17 DemiBold",  use: qsTr("Títulos de janela, diálogo e painel") },
                    { size: Theme.fontLarge,   bold: false, token: "fontLarge · 15",           use: qsTr("Mensagem de pasta vazia") },
                    { size: Theme.fontBody,    bold: false, token: "fontBody · 14",            use: qsTr("Texto normal, menus, botões") },
                    { size: Theme.fontSmall,   bold: false, token: "fontSmall · 13",           use: qsTr("Pesquisa, avisos, informação secundária") },
                    { size: Theme.fontCaption, bold: false, token: "fontCaption · 12",         use: qsTr("Legendas e títulos de grupo") }
                ]
                Row {
                    required property var modelData
                    spacing: 24
                    Text {
                        width: 360
                        text: qsTr("Perspicio OS — simples e elegante")
                        color: Theme.text
                        font.pixelSize: modelData.size
                        font.weight: modelData.bold ? Font.DemiBold : Font.Normal
                        elide: Text.ElideRight
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        Text { text: modelData.token; color: Theme.text; font.pixelSize: Theme.fontSmall }
                        Caption { text: modelData.use }
                    }
                }
            }
        }
    }
    GallerySection {
        title: qsTr("Cores de texto")
        Row {
            spacing: 24
            Text { text: "text"; color: Theme.text; font.pixelSize: Theme.fontBody }
            Text { text: "subtext"; color: Theme.subtext; font.pixelSize: Theme.fontBody }
            Text { text: "accent"; color: Theme.accent; font.pixelSize: Theme.fontBody }
            Text { text: "danger"; color: Theme.danger; font.pixelSize: Theme.fontBody }
        }
    }
    GallerySection {
        title: qsTr("Ícones de texto (glyphs)")
        note: qsTr("O Fine e o Iris usam caracteres Unicode como ícones de barra (20 px). A aparência depende da fonte instalada; um conjunto de ícones próprio fica para uma versão futura.")
        Row {
            spacing: 10
            Repeater {
                model: ["‹", "›", "↑", "▦", "☰", "−", "+", "↺", "↻", "ⓘ", "⤢", "⋯", "×"]
                Text { required property string modelData; text: modelData; color: Theme.text; font.pixelSize: Theme.fontGlyph }
            }
        }
    }
}
