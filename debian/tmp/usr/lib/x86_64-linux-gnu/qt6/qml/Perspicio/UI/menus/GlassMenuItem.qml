import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// Item de menu. Itens invisíveis não ocupam espaço.
// 0.1.1: sem clip (cada item virava um lote de desenho separado na GPU) e sem o indicador
// de "marcado" do estilo Basic, que era criado em todo item e nunca aparecia.
MenuItem {
    id: control

    implicitWidth: Theme.menuWidth - Theme.menuPadding * 2
    implicitHeight: visible ? Theme.menuItemHeight : 0
    height: visible ? implicitHeight : 0
    indicator: null

    contentItem: Text {
        text: control.text
        color: Theme.text
        opacity: control.enabled ? 1.0 : Theme.opacityDisabled
        font.pixelSize: Theme.fontBody
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        leftPadding: 10
        rightPadding: control.subMenu ? 22 : 0
    }

    // seta dos submenus
    arrow: Text {
        visible: control.subMenu !== null
        x: control.width - width - 10
        anchors.verticalCenter: parent.verticalCenter
        text: "\u203A"
        color: Theme.text
        font.pixelSize: Theme.fontMenuArrow
    }

    background: Rectangle {
        radius: Theme.menuItemRadius
        color: control.highlighted && control.enabled ? Theme.hover : "transparent"
    }
}
