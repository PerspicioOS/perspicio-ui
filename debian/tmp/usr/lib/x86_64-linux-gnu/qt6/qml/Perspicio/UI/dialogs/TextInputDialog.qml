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
    property string text
    signal submitted(string value)

    function openWith(titleText, initial, okLabel, selectWhole) {
        title = titleText
        okText = okLabel
        selectAll = selectWhole === true
        text = initial
        open()
    }

    function submit() {
        var v = text.trim()
        if (v.length === 0)
            return
        close()
        submitted(v)
    }

    width: 380

    // Campo de texto (existe a partir da primeira abertura)
    readonly property Item _field: contentItem && contentItem.item ? contentItem.item.field : null

    onOpened: {
        if (!_field)
            return
        _field.forceActiveFocus()
        var dot = text.lastIndexOf(".")
        _field.select(0, (!selectAll && dot > 0) ? dot : text.length)
    }

    // 0.1.1: o conteúdo só é criado na primeira vez que a janelinha abre e depois é mantido.
    // Janelinhas que nunca abrem não custam memória nem tempo de abertura do app.
    property bool _built: false
    onVisibleChanged: if (visible) _built = true
    contentItem: Loader {
        active: dlg._built || dlg.visible
        sourceComponent: ColumnLayout {
            property alias field: field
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
                objectName: "textInputField"
                text: dlg.text
                onTextEdited: dlg.text = text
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
}
