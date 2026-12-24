// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import Perspicio.UI

// Ícone de traço do PFileDialog (uso interno), na cor do tema. Mesmo desenho do Glyph da PStore.
Image {
    property string name
    property color color: Theme.text
    property real size: 18

    width: size
    height: size
    sourceSize: Qt.size(Math.ceil(size * Screen.devicePixelRatio), Math.ceil(size * Screen.devicePixelRatio))
    source: name === "" ? "" : "image://perspicio-icon/" + name + "/" + color.toString().slice(-6)
}
