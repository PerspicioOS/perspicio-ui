import QtQuick
import Perspicio.UI

// Bloco da Gallery: título, explicação curta e o conteúdo demonstrado.
Column {
    id: section
    property string title
    property string note
    property bool proposal: false
    default property alias content: body.data

    width: parent ? parent.width : 600
    spacing: 10

    Row {
        spacing: 10
        Text {
            text: section.title
            color: Theme.text
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
        }
        Rectangle {
            visible: section.proposal
            anchors.verticalCenter: parent.verticalCenter
            width: tag.implicitWidth + 16
            height: 22
            radius: 11
            color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18)
            Text {
                id: tag
                anchors.centerIn: parent
                text: qsTr("Proposta · aguarda aprovação")
                color: Theme.text
                font.pixelSize: Theme.fontCaption
            }
        }
    }
    Text {
        visible: section.note !== ""
        width: parent.width
        text: section.note
        color: Theme.subtext
        font.pixelSize: Theme.fontSmall
        wrapMode: Text.Wrap
    }
    Item { id: body; width: parent.width; height: childrenRect.height }
}
