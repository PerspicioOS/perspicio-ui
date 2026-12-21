import QtQuick
import Perspicio.UI

// Contorno mostrado só quando o controle recebe o foco pelo teclado (Tab).
// Coloque dentro do controle: FocusRing { shown: parent.activeFocus; radius: parent.radius + 3 }
// [Novo na 0.1.0 — pendente de aprovação visual]
Rectangle {
    property bool shown: false
    anchors.fill: parent
    anchors.margins: -3
    color: "transparent"
    border.width: Theme.focusRingWidth
    border.color: Theme.accent
    visible: shown
    z: 10
}
