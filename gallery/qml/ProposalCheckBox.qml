import QtQuick
import Perspicio.UI

// PROPOSTA (não faz parte do módulo): caixa de seleção feita só com tokens existentes.
// Caixa 18 × 18, raio 5; desmarcada = fieldBg + borda; marcada = destaque com ✓.
Row {
    id: box
    property bool checked: false
    property string text
    spacing: 8
    activeFocusOnTab: true
    Accessible.role: Accessible.CheckBox
    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: checked
    Keys.onSpacePressed: checked = !checked

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 18; height: 18; radius: 5
        color: box.checked ? Theme.accent : (hover.hovered ? Theme.hover : Theme.fieldBg)
        border.color: box.checked ? Theme.accent : Theme.border
        Behavior on color { ColorAnimation { duration: Theme.durationPress } }
        Text {
            anchors.centerIn: parent
            visible: box.checked
            text: "✓"
            color: Theme.accentText
            font.pixelSize: Theme.fontSmall
            font.weight: Font.DemiBold
        }
        FocusRing { shown: box.activeFocus; radius: parent.radius + 3 }
    }
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: box.text
        color: Theme.text
        font.pixelSize: Theme.fontBody
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: box.checked = !box.checked }
}
