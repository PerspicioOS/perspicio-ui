import QtQuick
import Perspicio.UI

// Aviso curto que aparece e some sozinho. Posicione com anchors; chame show("mensagem").
Rectangle {
    id: toast

    property bool shown: false
    property real maxWidth: parent ? parent.width - 60 : 400   // Fine usa parent.width - 300
    property int timeout: Theme.toastTimeout
    property alias text: label.text

    function show(message) {
        label.text = message
        shown = true
        timer.restart()
    }
    function hide() { shown = false; timer.stop() }

    width: Math.min(label.implicitWidth + 40, maxWidth)
    height: Theme.toastHeight
    radius: height / 2
    color: Theme.menuBg
    border.color: Theme.border
    visible: opacity > 0
    opacity: shown ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.durationFade } }

    Accessible.role: Accessible.AlertMessage
    Accessible.name: label.text

    Text {
        id: label
        anchors.centerIn: parent
        width: parent.width - 28
        horizontalAlignment: Text.AlignHCenter
        color: Theme.text
        font.pixelSize: Theme.fontSmall
        elide: Text.ElideRight
    }
    Timer { id: timer; interval: toast.timeout; onTriggered: toast.shown = false }
}
