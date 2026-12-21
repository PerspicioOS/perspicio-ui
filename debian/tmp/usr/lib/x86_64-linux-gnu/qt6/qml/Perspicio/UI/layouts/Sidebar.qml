import QtQuick
import Perspicio.UI

// Barra lateral: fundo levemente destacado, cantos da esquerda acompanhando a janela e um
// cabeçalho de 56 px com o nome do app (que também arrasta a janela). Os itens entram numa
// coluna com margem 10 e espaçamento 2 (use SidebarItem e SidebarSection).
Rectangle {
    id: root

    property string title
    property real cornerRadius: Theme.radius     // use GlassWindow.innerCornerRadius
    default property alias content: column.data

    implicitWidth: Theme.sidebarWidth
    color: Theme.sidebarBg
    topLeftRadius: cornerRadius
    bottomLeftRadius: cornerRadius

    Item {
        id: header
        width: parent.width
        height: Theme.toolbarHeight

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: 20
            text: root.title
            color: Theme.text
            font.pixelSize: Theme.fontHeader
            font.weight: Font.DemiBold
            Accessible.role: Accessible.Heading
        }

        DragHandler {
            target: null
            onActiveChanged: if (active) root.Window.window.startSystemMove()
        }
    }

    Column {
        id: column
        anchors.top: header.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 10
        spacing: 2
    }
}
