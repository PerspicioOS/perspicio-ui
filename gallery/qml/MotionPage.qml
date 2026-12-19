import QtQuick
import Perspicio.UI

Page {
    id: page
    property bool on: true

    GallerySection {
        title: qsTr("Durações")
        note: qsTr("Animações curtas e funcionais. Com animações reduzidas (KDE em \"Instantânea\" ou o botão abaixo), todas viram 0 e a barra indeterminada para. Agora: %1.")
                .arg(Theme.reduceMotion ? qsTr("reduzidas") : qsTr("normais"))
        Column {
            spacing: 14
            Row {
                spacing: 8
                PillButton { text: qsTr("Alternar tudo"); primary: true; onClicked: page.on = !page.on }
                PillButton {
                    text: Theme.reduceMotion ? qsTr("Animações reduzidas: ligadas") : qsTr("Animações reduzidas: desligadas")
                    onClicked: Theme.reduceMotion = !Theme.reduceMotion
                }
            }
            Repeater {
                model: [
                    { d: Theme.durationPress,    name: "durationPress · 80 ms",     use: qsTr("botão pressionado, alça do slider"), ease: Easing.Linear },
                    { d: Theme.durationProgress, name: "durationProgress · 100 ms", use: qsTr("barra de progresso"), ease: Easing.Linear },
                    { d: Theme.durationFade,     name: "durationFade · 150 ms",     use: qsTr("avisos e cartões aparecendo"), ease: Easing.Linear },
                    { d: Theme.durationPanel,    name: "durationPanel · 160 ms",    use: qsTr("painel lateral (OutCubic)"), ease: Easing.OutCubic },
                    { d: Theme.durationNav,      name: "durationNav · 180 ms",      use: qsTr("botões que somem sozinhos"), ease: Easing.Linear }
                ]
                Row {
                    required property var modelData
                    spacing: 16
                    Item {
                        width: 300; height: 28
                        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width; height: 4; radius: 2; color: Theme.fieldBg }
                        Rectangle {
                            width: 28; height: 28; radius: 14; color: Theme.accent
                            x: page.on ? parent.width - width : 0
                            Behavior on x { NumberAnimation { duration: modelData.d; easing.type: modelData.ease } }
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        Text { text: modelData.name; color: Theme.text; font.pixelSize: Theme.fontSmall }
                        Caption { text: modelData.use }
                    }
                }
            }
        }
    }
    GallerySection {
        title: qsTr("Aparecer e sumir")
        Row {
            spacing: 16
            PillButton { text: qsTr("Mostrar / esconder"); onClicked: card.shown = !card.shown }
            ProgressCard { id: card; shown: true; text: qsTr("Movendo para a lixeira…"); value: -1 }
        }
    }
}
