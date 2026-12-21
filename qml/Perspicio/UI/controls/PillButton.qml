import QtQuick
import Perspicio.UI

// Botão em formato de pílula (Fine/Iris). primary = cor de destaque; danger = vermelho.
Rectangle {
    id: btn

    property string text
    property bool primary: false
    property bool danger: false
    signal clicked()

    implicitWidth: label.implicitWidth + Theme.buttonPadding * 2
    implicitHeight: Theme.buttonHeight
    radius: height / 2
    readonly property color baseColor: danger ? Theme.danger : Theme.accent
    color: primary ? (tap.pressed ? Qt.darker(baseColor, 1.2) : baseColor)
                   : (hover.hovered ? Theme.hover : Theme.fieldBg)

    // Teclado e leitores de tela
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: if (enabled) clicked()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (btn.enabled) btn.clicked()
            event.accepted = true
        }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: btn.text
        color: btn.primary ? (btn.danger ? "white" : Theme.accentText) : Theme.text
        font.pixelSize: Theme.fontBody
    }

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { id: tap; onTapped: btn.clicked() }

    // Contorno de foco criado só quando o controle recebe foco pela primeira vez (0.1.1)
    property Item _focusRing: null
    onActiveFocusChanged: {
        if (activeFocus && !_focusRing)
            _focusRing = Qt.createComponent("Perspicio.UI", "FocusRing").createObject(btn, {
                shown: Qt.binding(() => btn.activeFocus),
                radius: Qt.binding(() => btn.radius + 3)
            })
    }
}
