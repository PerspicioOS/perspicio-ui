import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Item da barra lateral: ícone de 22 px, nome, destaque quando atual e borda de destaque
// quando algo é arrastado por cima. Com acceptDrops, recebe itens soltos (sinal dropped).
// Conteúdo extra (ex.: botão de ejetar) entra à direita.
Rectangle {
    id: item

    property string text
    property url iconSource
    property bool current: false
    property bool dropHighlight: false          // força a borda de "soltar aqui"
    property bool acceptDrops: false
    readonly property bool dragOver: dropArea.containsDrag
    property int rightMargin: 10                 // Fine usa 6 quando há botão de ejetar
    default property alias trailing: trailingRow.data
    signal clicked()
    signal dropped(var drop)                    // drop.urls, drop.hasUrls… (já aceito)

    width: parent ? parent.width : implicitWidth
    implicitWidth: Theme.sidebarWidth - 20
    height: Theme.sidebarItemHeight
    radius: Theme.itemRadius
    color: (dropHighlight || dragOver || current) ? Theme.selected
                                                  : (hover.hovered ? Theme.hover : "transparent")
    border.width: (dropHighlight || dragOver) ? 2 : 0
    border.color: Theme.accent

    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: clicked()
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            item.clicked()
            event.accepted = true
        }
    }

    DropArea {
        id: dropArea
        anchors.fill: parent
        enabled: item.acceptDrops
        onDropped: drop => {
            drop.acceptProposedAction()
            item.dropped(drop)
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: item.rightMargin
        spacing: 10

        Image {
            visible: item.iconSource.toString() !== ""
            source: item.iconSource
            sourceSize: Qt.size(Theme.iconSize, Theme.iconSize)
            Layout.preferredWidth: Theme.iconSize
            Layout.preferredHeight: Theme.iconSize
        }
        Text {
            text: item.text
            color: Theme.text
            font.pixelSize: Theme.fontBody
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
        Row { id: trailingRow; visible: children.length > 0 }
    }

    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
    TapHandler { onTapped: item.clicked() }

    // Contorno de foco criado só quando o controle recebe foco pela primeira vez (0.1.1)
    property Item _focusRing: null
    onActiveFocusChanged: {
        if (activeFocus && !_focusRing)
            _focusRing = Qt.createComponent("Perspicio.UI", "FocusRing").createObject(item, {
                shown: Qt.binding(() => item.activeFocus),
                radius: Qt.binding(() => item.radius + 3)
            })
    }
}
