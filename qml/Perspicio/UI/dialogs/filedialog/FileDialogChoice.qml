// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import Perspicio.UI

// Opção de um grupo de filtros do PFileDialog (uso interno). Mesmo desenho do ChoicePill da
// PStore: a escolhida fica na cor de seleção do tema, com borda de destaque.
Rectangle {
    id: pill

    property string text
    property bool checked: false
    signal clicked()

    implicitWidth: label.implicitWidth + 26
    implicitHeight: 32
    radius: 16
    color: checked ? Theme.selected : (hover.hovered ? Theme.hover : Theme.fieldBg)
    border.width: checked ? 1 : 0
    border.color: Theme.accent

    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: checked
    Accessible.onPressAction: clicked()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            pill.clicked()
            event.accepted = true
        }
    }

    Text {
        id: label
        anchors.centerIn: parent
        text: pill.text
        color: Theme.text
        font.pixelSize: Theme.fontSmall
    }
    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: pill.clicked() }
    FocusRing { shown: pill.activeFocus; radius: pill.radius + 3 }
}
