import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Janela "Sobre": ícone, nome e versão, descrição e uma linha sobre licença e privacidade.
GlassDialog {
    id: dlg

    property string appName
    property string version
    property url iconSource
    property string description
    property string details        // ex.: "Software livre · …\nSem anúncios, sem rastreamento…"
    property string closeText: qsTr("Fechar")

    width: 340
    padding: 24

    // 0.1.1: o conteúdo só é criado na primeira vez que a janelinha abre e depois é mantido.
    // Janelinhas que nunca abrem não custam memória nem tempo de abertura do app.
    property bool _built: false
    onVisibleChanged: if (visible) _built = true
    contentItem: Loader {
        active: dlg._built || dlg.visible
        sourceComponent: ColumnLayout {
            spacing: 6

            Image {
                visible: dlg.iconSource.toString() !== ""
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 8
                source: dlg.iconSource
                sourceSize: Qt.size(72, 72)
            }
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: dlg.version !== "" ? dlg.appName + " " + dlg.version : dlg.appName
                color: Theme.text
                font.pixelSize: Theme.fontTitle
                font.weight: Font.DemiBold
            }
            Text {
                visible: text !== ""
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: dlg.description
                color: Theme.subtext
                font.pixelSize: Theme.fontBody
                wrapMode: Text.Wrap
            }
            Text {
                visible: text !== ""
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: dlg.details
                color: Theme.subtext
                font.pixelSize: Theme.fontCaption
                wrapMode: Text.Wrap
            }
            PillButton {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 12
                text: dlg.closeText
                onClicked: dlg.close()
            }
        }
    }
}
