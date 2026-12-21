import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Estado vazio ou de erro, centralizado.
// - Completo (Iris): ícone opcional, título, mensagem e botão de ação.
// - Só texto (Fine): deixe title e iconSource vazios; a mensagem sai em 15 px, cor secundária.
Item {
    id: root

    property url iconSource
    property string title
    property string message
    property string actionText
    property bool error: false            // ícone mais apagado e sem botão
    property bool onDark: false           // sobre fundo imersivo (tela cheia): texto sempre claro
    signal actionTriggered()

    readonly property bool compact: title === "" && iconSource.toString() === ""

    // Só texto: exatamente como o Fine ("Esta pasta está vazia")
    Text {
        visible: root.compact
        anchors.centerIn: parent
        text: root.message
        color: root.onDark ? Theme.subtextOnDark : Theme.subtext
        font.pixelSize: Theme.fontLarge
    }

    ColumnLayout {
        visible: !root.compact
        anchors.centerIn: parent
        width: Math.min(root.width - 48, 420)
        spacing: 10

        Image {
            visible: root.iconSource.toString() !== ""
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: 8
            objectName: "emptyStateIcon"
            // 0.1.1: só carrega quando o estado vazio aparece (páginas escondidas não decodificam)
            property bool wanted: false
            source: (root.visible || wanted) ? root.iconSource : ""
            onVisibleChanged: if (visible) wanted = true
            Component.onCompleted: if (visible) wanted = true
            sourceSize: Qt.size(88, 88)
            opacity: root.error ? 0.45 : 0.9
        }
        Text {
            visible: root.title !== ""
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: root.title
            color: root.onDark ? Theme.textOnDark : Theme.text
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
            wrapMode: Text.Wrap
        }
        Text {
            visible: root.message !== ""
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: root.message
            color: root.onDark ? Theme.subtextOnDark : Theme.subtext
            font.pixelSize: Theme.fontBody
            wrapMode: Text.Wrap
        }
        PillButton {
            visible: !root.error && root.actionText !== ""
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 10
            text: root.actionText
            primary: true
            onClicked: root.actionTriggered()
        }
    }
}
