import QtQuick
import Perspicio.UI

// Minimizar, maximizar/restaurar e fechar, nas cores do Perspicio. Age na janela onde está.
Row {
    id: controls

    property bool canMinimize: true
    property bool canMaximize: true
    readonly property Window win: Window.window

    spacing: Theme.windowControlSpacing

    WindowControlButton {
        visible: controls.canMinimize
        dotColor: Theme.windowMinimize
        accessibleName: qsTr("Minimizar")
        onClicked: controls.win.showMinimized()
    }
    WindowControlButton {
        visible: controls.canMaximize
        dotColor: Theme.windowMaximize
        accessibleName: controls.win && controls.win.visibility === Window.Maximized
                        ? qsTr("Restaurar") : qsTr("Maximizar")
        onClicked: {
            if (controls.win.visibility === Window.Maximized) controls.win.showNormal()
            else controls.win.showMaximized()
        }
    }
    WindowControlButton {
        dotColor: Theme.windowClose
        accessibleName: qsTr("Fechar")
        onClicked: controls.win.close()
    }
}
