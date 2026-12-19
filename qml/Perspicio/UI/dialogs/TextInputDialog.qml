import QtQuick
import QtQuick.Layouts
import Perspicio.UI

// Janelinha para digitar um texto (renomear, nova pasta). Ao abrir, seleciona o nome sem a
// extensão, a menos que selectAll seja verdadeiro (pastas).
GlassDialog {
    id: dlg

    property string title
    property string okText: qsTr("OK")
    property string cancelText: qsTr("Cancelar")
    property string placeholderText
    property bool selectAll: false
    property alias text: field.text
    signal submitted(string value)

    function openWith(titleText, initial, okLabel, selectWhole) {
        title = titleText
        okText = okLabel
        selectAll = selectWhole === true
        field.text = initial
        open()
    }

    function submit() {
        var v = field.text.trim()
        if (v.length === 0)
            return
        close()
        submitted(v)
    }

    width: 380

    onOpened: {
        field.forceActiveFocus()
        var dot = field.text.lastIndexOf(".")
        field.select(0, (!selectAll && dot > 0) ? dot : field.text.length)
    }

    contentItem: ColumnLayout {
        spacing: 14

        Text {
            text: dlg.title
            color: Theme.text
            font.pixelSize: Theme.fontTitle
            font.weight: Font.DemiBold
        }

        GlassTextField {
            id: field
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.fieldHeight
            placeholderText: dlg.placeholderText
            onAccepted: dlg.submit()
        }

        RowLayout {
            Layout.alignment: Qt.AlignRight
            spacing: 8
            PillButton { text: dlg.cancelText; onClicked: dlg.close() }
            PillButton { text: dlg.okText; primary: true; onClicked: dlg.submit() }
        }
    }
}
