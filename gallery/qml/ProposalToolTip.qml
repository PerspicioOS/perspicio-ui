import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// PROPOSTA (não faz parte do módulo): dica de ferramenta.
// Fundo de menu, borda fina, raio 9, texto 12, aparece após 600 ms parado em cima.
ToolTip {
    id: tip
    delay: 600
    timeout: 5000
    padding: 0
    leftPadding: 10
    rightPadding: 10
    topPadding: 6
    bottomPadding: 6
    contentItem: Text {
        text: tip.text
        color: Theme.text
        font.pixelSize: Theme.fontCaption
    }
    background: Rectangle {
        radius: Theme.menuItemRadius
        color: Theme.menuBg
        border.color: Theme.border
    }
    enter: Transition { NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.durationFade } }
    exit: Transition { NumberAnimation { property: "opacity"; from: 1; to: 0; duration: Theme.durationFade } }
}
