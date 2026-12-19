import QtQuick
import Perspicio.UI

// Barra de progresso fina. value de 0 a 1; valor negativo = indeterminado (vai e volta).
Rectangle {
    id: root

    property real value: 0
    property bool running: true          // desligue quando a barra estiver escondida
    readonly property bool indeterminate: value < 0

    implicitWidth: 200
    implicitHeight: 8
    radius: 4
    color: Theme.fieldBg

    Accessible.role: Accessible.ProgressBar
    Accessible.name: indeterminate ? qsTr("Em andamento") : Math.round(value * 100) + "%"

    Rectangle {
        id: bar
        width: root.indeterminate ? root.width * 0.3 : root.width * Math.max(0, Math.min(1, root.value))
        height: parent.height
        radius: 4
        color: Theme.accent
        Behavior on width { enabled: !root.indeterminate; NumberAnimation { duration: Theme.durationProgress } }

        SequentialAnimation on x {
            running: root.indeterminate && root.running && !Theme.reduceMotion
            loops: Animation.Infinite
            onRunningChanged: if (!running) bar.x = 0
            NumberAnimation { from: 0; to: root.width * 0.7; duration: Theme.durationIndeterminate
                              easing.type: Easing.InOutQuad }
            NumberAnimation { from: root.width * 0.7; to: 0; duration: Theme.durationIndeterminate
                              easing.type: Easing.InOutQuad }
        }
    }
}
