import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// Campo de texto das janelinhas (renomear, nova pasta). A borda vira cor de destaque com o foco.
TextField {
    id: field

    implicitHeight: Theme.fieldHeight
    color: Theme.text
    placeholderTextColor: Theme.subtext
    font.pixelSize: Theme.fontBody
    selectByMouse: true
    leftPadding: 14
    Accessible.name: placeholderText

    background: Rectangle {
        radius: Theme.fieldRadius
        color: Theme.fieldBg
        border.width: 2
        border.color: field.activeFocus ? Theme.accent : "transparent"
    }
}
