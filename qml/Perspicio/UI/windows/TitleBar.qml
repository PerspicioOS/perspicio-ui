import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Barra superior integrada: arrasta a janela, clique duplo maximiza e termina com os botões
// de janela. O conteúdo (botões, título, pesquisa) entra numa linha com espaçamento 6.
Item {
    id: bar

    property int leftMargin: 14          // Fine 14 (começa com botões); Iris 18 (começa com texto)
    property int rightMargin: 16
    property bool showWindowControls: true
    default property alias content: row.data

    implicitHeight: Theme.toolbarHeight
    Layout.fillWidth: true
    Layout.preferredHeight: Theme.toolbarHeight

    DragHandler {
        target: null
        onActiveChanged: if (active) bar.Window.window.startSystemMove()
    }
    TapHandler {
        onDoubleTapped: {
            const w = bar.Window.window
            if (w.visibility === Window.Maximized) w.showNormal(); else w.showMaximized()
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: bar.leftMargin
        anchors.rightMargin: bar.rightMargin
        spacing: Theme.toolbarSpacing

        RowLayout {
            id: row
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Theme.toolbarSpacing
        }

        WindowControls {
            visible: bar.showWindowControls
            Layout.leftMargin: 10
        }
    }
}
