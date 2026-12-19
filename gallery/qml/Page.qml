import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// Página rolável da Gallery. Os blocos (GallerySection) entram numa coluna.
Flickable {
    id: page
    default property alias content: column.data

    clip: true
    contentWidth: width
    contentHeight: column.implicitHeight + 48
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }

    Column {
        id: column
        x: 28
        y: 12
        width: page.width - 56
        spacing: 28
    }
}
