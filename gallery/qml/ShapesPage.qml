import QtQuick
import Perspicio.UI

Page {
    GallerySection {
        title: qsTr("Arredondamentos")
        Flow {
            width: parent.width; spacing: 16
            Repeater {
                model: [
                    { r: Theme.radius,         name: "radius · 18",         use: qsTr("janela") },
                    { r: Theme.dialogRadius,   name: "dialogRadius · 20",   use: qsTr("diálogos, painéis") },
                    { r: Theme.searchRadius,   name: "searchRadius · 17",   use: qsTr("pesquisa") },
                    { r: Theme.menuRadius,     name: "menuRadius · 14",     use: qsTr("menus") },
                    { r: Theme.fieldRadius,    name: "fieldRadius · 14",    use: qsTr("campos de texto") },
                    { r: Theme.itemRadius,     name: "itemRadius · 10",     use: qsTr("itens, botões de barra") },
                    { r: Theme.menuItemRadius, name: "menuItemRadius · 9",  use: qsTr("itens de menu") }
                ]
                Column {
                    required property var modelData
                    spacing: 6
                    Rectangle { width: 120; height: 80; radius: modelData.r; color: Theme.fieldBg; border.color: Theme.border }
                    Text { text: modelData.name; color: Theme.text; font.pixelSize: Theme.fontSmall }
                    Caption { text: modelData.use }
                }
            }
        }
    }
    GallerySection {
        title: qsTr("Transparência e desfoque")
        note: qsTr("O fundo da janela fica a 74% quando o KWin desfoca o que está atrás e a 95% quando o desfoque não existe (outro compositor) ou com transparência reduzida. Desfoque nesta janela: %1.")
                .arg(Theme.blur ? qsTr("ativo") : qsTr("indisponível"))
        Column {
            spacing: 12
            Item {
                width: 620; height: 150
                // Fundo colorido para enxergar a transparência
                Rectangle { anchors.fill: parent; radius: Theme.dialogRadius
                    gradient: Gradient { orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#FF7A59" }
                        GradientStop { position: 0.5; color: "#7A5CFF" }
                        GradientStop { position: 1; color: "#2EC4B6" } } }
                Row {
                    anchors.centerIn: parent; spacing: 20
                    Repeater {
                        model: [0.74, 0.95]
                        Rectangle {
                            required property real modelData
                            width: 260; height: 100; radius: Theme.radius
                            color: Theme.dark ? Qt.rgba(0.09, 0.10, 0.12, modelData) : Qt.rgba(0.97, 0.97, 0.98, modelData)
                            border.color: Theme.border
                            Text { anchors.centerIn: parent; color: Theme.text; font.pixelSize: Theme.fontBody
                                   text: modelData === 0.74 ? qsTr("74% · com desfoque") : qsTr("95% · sem desfoque") }
                        }
                    }
                }
            }
            Row {
                spacing: 8
                PillButton {
                    text: Theme.reduceTransparency ? qsTr("Transparência reduzida: ligada") : qsTr("Transparência reduzida: desligada")
                    primary: Theme.reduceTransparency
                    onClicked: Theme.reduceTransparency = !Theme.reduceTransparency
                }
            }
        }
    }
}
