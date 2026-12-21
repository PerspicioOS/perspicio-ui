import QtQuick
import QtQuick.Controls.Basic
import Perspicio.UI

// Campo de pesquisa arredondado da barra de ferramentas (Fine: "Buscar nesta pasta").
TextField {
    implicitWidth: Theme.searchWidth
    implicitHeight: Theme.searchHeight
    placeholderTextColor: Theme.subtext
    color: Theme.text
    font.pixelSize: Theme.fontSmall
    leftPadding: 14
    selectByMouse: true
    Accessible.role: Accessible.EditableText
    Accessible.name: placeholderText

    background: Rectangle { radius: Theme.searchRadius; color: Theme.fieldBg }
}
