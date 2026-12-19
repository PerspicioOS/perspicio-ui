import QtQuick
import Perspicio.UI

// PROPOSTA (não faz parte do módulo): botão de alternância.
// Trilho 36 × 20 (raio 10), bolinha 16 branca com borda, desliza em 150 ms.
Row {
    id: sw
    property bool checked: false
    property string text
    spacing: 10
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: checked
    Keys.onSpacePressed: checked = !checked

    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: 36; height: 20; radius: 10
        color: sw.checked ? Theme.accent : Theme.fieldBg
        border.color: sw.checked ? Theme.accent : Theme.border
        Behavior on color { ColorAnimation { duration: Theme.durationFade } }
        Rectangle {
            width: 16; height: 16; radius: 8
            y: 2
            x: sw.checked ? track.width - width - 2 : 2
            color: "white"
            border.color: Theme.border
            Behavior on x { NumberAnimation { duration: Theme.durationFade; easing.type: Easing.OutCubic } }
        }
        FocusRing { shown: sw.activeFocus; radius: parent.radius + 3 }
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: sw.text
        color: Theme.text
        font.pixelSize: Theme.fontBody
    }
    HoverHandler { cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: sw.checked = !sw.checked }
}
