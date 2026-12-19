import QtQuick
import Perspicio.UI

// Amostra de cor sobre um fundo quadriculado (para mostrar transparência).
Column {
    property color swatch
    property string name
    property string value
    spacing: 6
    width: 150

    Rectangle {
        width: 150; height: 64
        radius: Theme.itemRadius
        clip: true
        color: "transparent"
        border.color: Theme.border
        Grid {
            anchors.fill: parent
            anchors.margins: 1
            columns: 19
            Repeater {
                model: 19 * 8
                Rectangle { required property int index; width: 8; height: 8
                            color: (index % 19 + Math.floor(index / 19)) % 2 ? "#BFC3CA" : "#EEF0F3" }
            }
        }
        Rectangle { anchors.fill: parent; anchors.margins: 1; radius: parent.radius - 1; color: swatch }
    }
    Text { text: name; color: Theme.text; font.pixelSize: Theme.fontSmall }
    Caption { text: value; width: 150; wrapMode: Text.Wrap }
}
