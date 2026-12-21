import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// Controle deslizante fino e arredondado (zoom dos ícones do Fine).
Slider {
    id: control

    implicitWidth: 90
    implicitHeight: Theme.toolbarButtonSize
    padding: 0

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + control.availableHeight / 2 - height / 2
        width: control.availableWidth
        height: 4
        radius: 2
        color: Theme.fieldBg

        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: 2
            color: Theme.accent
        }
    }

    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight / 2 - height / 2
        width: 16
        height: 16
        radius: 8
        color: "white"
        border.color: Theme.border
        border.width: 1
        scale: control.pressed ? 1.15 : 1.0
        Behavior on scale { NumberAnimation { duration: Theme.durationPress } }
        FocusRing { shown: control.visualFocus; radius: parent.radius + 3 }
    }
}
