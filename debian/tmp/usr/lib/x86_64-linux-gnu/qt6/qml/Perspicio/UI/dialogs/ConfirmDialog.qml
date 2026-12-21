import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Pergunta de confirmação. danger: true (padrão) pinta o botão de vermelho, para ações que
// não podem ser desfeitas; use false para confirmações comuns (Iris: "Usar o Iris…").
GlassDialog {
    id: dlg

    property string title
    property string message
    property string confirmText: qsTr("Confirmar")
    property string cancelText: qsTr("Cancelar")
    property bool danger: true
    signal confirmed()
    signal canceled()

    function openWith(titleText, messageText, confirmLabel) {
        title = titleText
        message = messageText
        confirmText = confirmLabel
        open()
    }

    width: 400

    // 0.1.1: o conteúdo só é criado na primeira vez que a janelinha abre e depois é mantido.
    // Janelinhas que nunca abrem não custam memória nem tempo de abertura do app.
    property bool _built: false
    onVisibleChanged: if (visible) _built = true
    contentItem: Loader {
        active: dlg._built || dlg.visible
        sourceComponent: ColumnLayout {
            spacing: 12

            Text {
                text: dlg.title
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
                Layout.fillWidth: true
                wrapMode: Text.Wrap
            }
            Text {
                text: dlg.message
                color: Theme.subtext
                font.pixelSize: Theme.fontBody
                Layout.fillWidth: true
                wrapMode: Text.Wrap
            }
            RowLayout {
                Layout.alignment: Qt.AlignRight
                Layout.topMargin: 6
                spacing: 8
                PillButton { text: dlg.cancelText; onClicked: { dlg.close(); dlg.canceled() } }
                PillButton {
                    id: confirmButton
                    text: dlg.confirmText
                    primary: true
                    danger: dlg.danger
                    onClicked: { dlg.close(); dlg.confirmed() }
                }
            }
        }
    }
}
