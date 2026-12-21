import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// Menu suspenso, de contexto ou submenu (coloque um GlassMenu dentro de outro).
Menu {
    padding: Theme.menuPadding
    delegate: GlassMenuItem {}
    background: Rectangle {
        implicitWidth: Theme.menuWidth
        radius: Theme.menuRadius
        color: Theme.menuBg
        border.color: Theme.border
    }
}
