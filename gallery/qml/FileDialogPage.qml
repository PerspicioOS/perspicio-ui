// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Perspicio OS
import QtQuick
import Perspicio.UI

Page {
    id: page

    function show(label, paths) {
        result.text = label + "\n" + (paths.length > 0 ? paths.join("\n") : qsTr("(nada)"))
    }

    GallerySection {
        title: "PFileDialog"
        note: qsTr("Seletor de arquivos da Perspicio UI, a partir do seletor da PStore 0.1.4. Lê as pastas sem travar a janela, mesmo em pastas enormes ou pendrives lentos. Teclado: setas, Enter, Backspace (pasta acima), Ctrl+H (ocultos), Ctrl+A (todos, em seleção múltipla) e digitar o começo do nome para achar.")
        Flow {
            width: parent.width
            spacing: 8
            PillButton { text: qsTr("Abrir arquivo…"); onClicked: openOne.open() }
            PillButton { text: qsTr("Abrir várias imagens…"); onClicked: openMany.open() }
            PillButton { text: qsTr("Salvar como…"); primary: true; onClicked: save.open() }
            PillButton { text: qsTr("Escolher pasta…"); onClicked: folder.open() }
        }
    }
    GallerySection {
        title: qsTr("Resultado")
        Caption { id: result; text: qsTr("Nenhuma escolha ainda."); width: parent.width; wrapMode: Text.WrapAnywhere }
    }
    GallerySection {
        title: qsTr("Uso")
        Rectangle {
            width: parent.width
            height: code.implicitHeight + 28
            radius: Theme.menuRadius
            color: Theme.fieldBg
            Text {
                id: code
                x: 14; y: 14
                width: parent.width - 28
                color: Theme.text
                font.family: "monospace"
                font.pixelSize: Theme.fontSmall
                textFormat: Text.PlainText
                text: 'PFileDialog {\n'
                    + '    id: openDialog\n'
                    + '    title: qsTr("Abrir imagem")\n'
                    + '    nameFilters: [qsTr("Imagens (*.png *.jpg)"), qsTr("Todos os arquivos (*)")]\n'
                    + '    onAccepted: viewer.load(selectedFile)\n'
                    + '}\n'
                    + '// openDialog.open()  ou  openDialog.openAt(pastaInicial)'
            }
        }
    }


    PFileDialog {
        id: openOne
        title: qsTr("Abrir arquivo")
        nameFilters: [qsTr("Documentos (*.pdf *.txt *.odt *.ods)"), qsTr("Imagens (*.png *.jpg *.webp)"), qsTr("Todos os arquivos (*)")]
        currentFilter: 2
        onAccepted: page.show(qsTr("Abrir:"), selectedFiles)
        onRejected: page.show(qsTr("Cancelado"), [])
    }
    PFileDialog {
        id: openMany
        title: qsTr("Abrir imagens")
        multiple: true
        nameFilters: [qsTr("Imagens (*.png *.jpg *.jpeg *.webp *.gif)"), qsTr("Todos os arquivos (*)")]
        onAccepted: page.show(qsTr("Abrir (%1):").arg(selectedFiles.length), selectedFiles)
        onRejected: page.show(qsTr("Cancelado"), [])
    }
    PFileDialog {
        id: save
        mode: PFileDialog.Save
        title: qsTr("Salvar documento")
        fileName: qsTr("Sem título")
        defaultSuffix: "txt"
        nameFilters: [qsTr("Texto (*.txt)"), qsTr("Markdown (*.md)"), qsTr("Todos os arquivos (*)")]
        onAccepted: page.show(qsTr("Salvar em:"), selectedFiles)
        onRejected: page.show(qsTr("Cancelado"), [])
    }
    PFileDialog {
        id: folder
        mode: PFileDialog.SelectFolder
        title: qsTr("Escolher pasta")
        onAccepted: page.show(qsTr("Pasta:"), selectedFiles)
        onRejected: page.show(qsTr("Cancelado"), [])
    }
}
