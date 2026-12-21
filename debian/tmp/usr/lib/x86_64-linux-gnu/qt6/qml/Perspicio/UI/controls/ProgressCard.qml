import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Cartão flutuante de progresso (Fine: copiar, mover, lixeira). Aparece com shown: true.
Rectangle {
    id: card

    property bool shown: false
    property string text
    property real value: -1              // negativo = indeterminado
    property bool cancelable: true
    property string cancelText: qsTr("Cancelar")
    signal canceled()

    implicitWidth: 380
    implicitHeight: 62
    radius: Theme.dialogRadius
    color: Theme.menuBg
    border.color: Theme.border
    visible: opacity > 0
    opacity: shown ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.durationFade } }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 18
        anchors.rightMargin: 18
        anchors.topMargin: 10
        anchors.bottomMargin: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                text: card.text
                color: Theme.text
                font.pixelSize: Theme.fontSmall
                elide: Text.ElideMiddle
            }
            Text {
                visible: card.cancelable
                text: card.cancelText
                color: Theme.accent
                font.pixelSize: Theme.fontSmall
                Accessible.role: Accessible.Button
                Accessible.name: text
                Accessible.onPressAction: card.canceled()
                HoverHandler { cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: card.canceled() }
            }
        }

        GlassProgressBar {
            Layout.fillWidth: true
            Layout.preferredHeight: 8
            value: card.value
            running: card.shown
        }
    }
}
