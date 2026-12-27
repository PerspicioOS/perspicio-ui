import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// Janela principal Liquid Glass: sem moldura do sistema, fundo translúcido com desfoque do
// KWin, cantos arredondados (retos quando maximizada ou em tela cheia), borda fina e bordas
// invisíveis de redimensionamento. O conteúdo fica dentro da moldura, a 1 px da borda.
ApplicationWindow {
    id: glassWindow

    readonly property bool maximized: visibility === Window.Maximized
    readonly property bool fullScreen: visibility === Window.FullScreen
    readonly property bool squareCorners: maximized || fullScreen
    readonly property int cornerRadius: squareCorners ? 0 : Theme.radius
    // Raio para o conteúdo encostado na moldura (ex.: barra lateral)
    readonly property int innerCornerRadius: squareCorners ? 0 : Theme.radius - 1
    readonly property bool blurAvailable: blur.available

    property color frameColor: Theme.windowBackground(blurAvailable)     // Iris em tela cheia: Theme.immersiveBg
    property bool frameBorder: true
    property bool resizable: true

    default property alias content: inner.data

    function toggleMaximize() {
        if (maximized) showNormal(); else showMaximized()
    }

    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    background: null

    // Desfoque do fundo (vidro fosco) feito pelo KWin; cantos acompanham o arredondamento
    WindowBlur {
        id: blur
        window: glassWindow
        radius: glassWindow.cornerRadius
        onAvailableChanged: Theme.blur = available
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: glassWindow.cornerRadius
        color: glassWindow.frameColor
        border.color: glassWindow.frameBorder ? Theme.border : "transparent"
        border.width: 1

        Item {
            id: inner
            anchors.fill: parent
            anchors.margins: 1
        }
    }

    ResizeHandles {
        anchors.fill: parent
        win: glassWindow
        visible: glassWindow.resizable && !glassWindow.squareCorners
    }
}
