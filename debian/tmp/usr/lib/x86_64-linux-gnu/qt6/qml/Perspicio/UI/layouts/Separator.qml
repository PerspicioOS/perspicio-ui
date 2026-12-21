import QtQuick
import Perspicio.UI

// Linha fina de separação. vertical: true para separar botões numa barra (22 px de altura).
Rectangle {
    property bool vertical: false

    implicitWidth: vertical ? 1 : 200
    implicitHeight: vertical ? 22 : 1
    color: Theme.border
}
