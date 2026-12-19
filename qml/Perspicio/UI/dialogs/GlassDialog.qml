import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// Base das janelinhas: centralizada, fundo escurecido, cantos de 20, Esc ou clique fora fecha.
// Monte o conteúdo em contentItem (veja ConfirmDialog, TextInputDialog e AboutDialog).
Popup {
    parent: Overlay.overlay
    anchors.centerIn: parent
    width: 400
    modal: true
    focus: true
    padding: Theme.dialogPadding
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    Overlay.modal: Rectangle { color: Theme.scrim; radius: Theme.radius }

    background: Rectangle {
        radius: Theme.dialogRadius
        color: Theme.menuBg
        border.color: Theme.border
    }
}
