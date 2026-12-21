import QtQuick
import Perspicio.UI

// Botão quadrado e discreto da barra de ferramentas, com um ícone de texto (glyph).
Rectangle {
    id: btn

    property string glyph
    property string accessibleName: glyph   // descreva a ação para leitores de tela ("Voltar")
    signal clicked()

    implicitWidth: Theme.toolbarButtonSize
    implicitHeight: Theme.toolbarButtonSize
    radius: Theme.itemRadius
    opacity: enabled ? 1.0 : Theme.opacityDisabledButton
    color: tap.pressed ? Theme.selected
                       : (hover.hovered ? Theme.hover : "transparent")

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: accessibleName
    Accessible.onPressAction: if (enabled) clicked()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (btn.enabled) btn.clicked()
            event.accepted = true
        }
    }

    Text {
        anchors.centerIn: parent
        text: btn.glyph
        color: Theme.text
        font.pixelSize: Theme.fontGlyph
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
