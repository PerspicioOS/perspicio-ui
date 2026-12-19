import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// PROPOSTA (não faz parte do módulo): informação, alerta e erro.
// Mesmo formato do ConfirmDialog, com um selo redondo de 32 px ao lado do título e um único
// botão. Cores do selo: destaque (informação), âmbar #FEBC2E (alerta, a mesma cor de
// minimizar) e danger #E5484D (erro). O âmbar como "cor de alerta" é uma proposta nova.
GlassDialog {
    id: dlg

    property string kind: "info"          // "info", "warning", "error"
    property string title
    property string message
    property string okText: qsTr("OK")

    readonly property color badgeColor: kind === "error" ? Theme.danger
                                      : kind === "warning" ? Theme.windowMinimize : Theme.accent

    function show(k, t, m) { kind = k; title = t; message = m; open() }

    width: 400
    onOpened: okButton.forceActiveFocus()

    contentItem: ColumnLayout {
        spacing: 12

        RowLayout {
            spacing: 12
            Rectangle {
                Layout.preferredWidth: 32
                Layout.preferredHeight: 32
                radius: 16
                color: dlg.badgeColor
                Text {
                    anchors.centerIn: parent
                    text: dlg.kind === "info" ? "i" : "!"
                    color: dlg.kind === "warning" ? "#1C1D21" : "white"
                    font.pixelSize: Theme.fontTitle
                    font.weight: Font.Bold
                }
            }
            Text {
                Layout.fillWidth: true
                text: dlg.title
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
            }
        }
        Text {
            Layout.fillWidth: true
            Layout.leftMargin: 44
            text: dlg.message
            color: Theme.subtext
            font.pixelSize: Theme.fontBody
            wrapMode: Text.Wrap
        }
        PillButton {
            id: okButton
            Layout.alignment: Qt.AlignRight
            Layout.topMargin: 6
            text: dlg.okText
            primary: true
            onClicked: dlg.close()
        }
    }
}
