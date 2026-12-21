import QtQuick
import Perspicio.UI

// Botão redondinho da barra de título (fechar, minimizar, maximizar).
Rectangle {
    id: dot

    property color dotColor
    property string accessibleName
    signal clicked()

    width: Theme.windowControlSize
    height: Theme.windowControlSize
    radius: width / 2
    color: dotColor
    opacity: dotHover.hovered || activeFocus ? 1.0 : Theme.opacityControlIdle

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: accessibleName
    Accessible.onPressAction: clicked()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            dot.clicked()
            event.accepted = true
        }
    }

    HoverHandler { id: dotHover }
    TapHandler { onTapped: dot.clicked() }

    // Contorno de foco criado só quando o controle recebe foco pela primeira vez (0.1.1)
    property Item _focusRing: null
    onActiveFocusChanged: {
        if (activeFocus && !_focusRing)
            _focusRing = Qt.createComponent("Perspicio.UI", "FocusRing").createObject(dot, {
                shown: Qt.binding(() => dot.activeFocus),
                radius: Qt.binding(() => dot.radius + 3)
            })
    }
}
