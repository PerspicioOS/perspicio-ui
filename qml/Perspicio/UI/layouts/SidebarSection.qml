import QtQuick
import Perspicio.UI

// Título de grupo da barra lateral (ex.: "Dispositivos").
Item {
    property alias text: label.text

    width: parent ? parent.width : implicitWidth
    implicitWidth: label.implicitWidth + 10
    height: visible ? Theme.sidebarSectionHeight : 0

    Text {
        id: label
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 4
        color: Theme.subtext
        font.pixelSize: Theme.fontCaption
        font.weight: Font.DemiBold
        Accessible.role: Accessible.Heading
    }
}
