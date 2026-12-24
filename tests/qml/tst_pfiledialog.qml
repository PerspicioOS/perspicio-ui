import QtQuick
import QtTest
import Perspicio.UI

// PFileDialog: modos, filtros, teclado, seleção múltipla, sobrescrita e cancelamento.
// Usa a pasta de exemplo criada por tst_quick.cpp (fileDialogTestDir).
TestCase {
    id: tc
    name: "PFileDialog"
    width: 900
    height: 700
    visible: true
    when: windowShown

    Component { id: dialogC; PFileDialog {} }
    SignalSpy { id: accepted; signalName: "accepted" }
    SignalSpy { id: rejected; signalName: "rejected" }

    function openDialog(props) {
        const d = createTemporaryObject(dialogC, tc, props || {})
        accepted.target = d; accepted.clear()
        rejected.target = d; rejected.clear()
        d.folder = fileDialogTestDir
        d.open()
        tryVerify(() => d.opened)
        const list = findChild(d.contentItem, "fileDialogList")
        tryVerify(() => list && list.count > 0, 3000)
        return d
    }
    function list(d) { return findChild(d.contentItem, "fileDialogList") }
    function rowOf(d, name) {
        const l = list(d)
        for (let r = 0; r < l.count; ++r)
            if (l.model.get(r).name === name) return r
        return -1
    }

    function test_openListsFoldersThenFiles() {
        const d = openDialog()
        compare(d.mode, PFileDialog.Open)
        const l = list(d)
        compare(l.count, 6)                               // 2 pastas + 4 arquivos, sem ocultos
        compare(l.model.get(0).name, "fotos")
        compare(l.model.get(1).name, "Projetos")
        compare(l.model.get(2).name, "foto 1.png")
    }

    function test_filters() {
        const d = openDialog({ nameFilters: ["Imagens (*.png *.jpg)", "Texto (*.txt)", "Todos os arquivos (*)"] })
        compare(list(d).count, 4)                         // 2 pastas + 2 imagens
        d.currentFilter = 1
        compare(list(d).count, 3)
        d.currentFilter = 2
        compare(list(d).count, 6)
    }

    function test_keyboardOpenFile() {
        const d = openDialog()
        list(d).forceActiveFocus()
        keyClick(Qt.Key_Down)                             // fotos
        keyClick(Qt.Key_Down)                             // Projetos
        keyClick(Qt.Key_Down)                             // foto 1.png
        keyClick(Qt.Key_Return)
        compare(accepted.count, 1)
        compare(d.selectedFile, fileDialogTestDir + "/foto 1.png")
    }

    function test_keyboardNavigatesFolders() {
        const d = openDialog()
        const l = list(d)
        l.forceActiveFocus()
        keyClick(Qt.Key_P)                                // digitar para achar: Projetos
        compare(l.currentIndex, rowOf(d, "Projetos"))
        keyClick(Qt.Key_Return)
        tryCompare(d, "folder", fileDialogTestDir + "/Projetos")
        tryVerify(() => l.count === 1)                    // Site
        keyClick(Qt.Key_Backspace)
        tryCompare(d, "folder", fileDialogTestDir)
    }

    function test_hiddenToggle() {
        const d = openDialog()
        list(d).forceActiveFocus()
        keyClick(Qt.Key_H, Qt.ControlModifier)
        verify(d.showHidden)
        compare(list(d).count, 7)
    }

    function test_multipleSelection() {
        const d = openDialog({ multiple: true })
        const l = list(d)
        l.forceActiveFocus()
        l.model.select(rowOf(d, "foto 1.png"), PFileDialogModel.Replace)
        l.model.select(rowOf(d, "notas.txt"), PFileDialogModel.Toggle)
        const accept = findChild(d.contentItem, "fileDialogAccept")
        verify(accept.enabled)
        mouseClick(accept)
        compare(accepted.count, 1)
        compare(d.selectedFiles.length, 2)
        compare(d.selectedFiles[1], fileDialogTestDir + "/notas.txt")
    }

    function test_ctrlAInMultiple() {
        const d = openDialog({ multiple: true })
        list(d).forceActiveFocus()
        keyClick(Qt.Key_A, Qt.ControlModifier)
        compare(list(d).model.selectedFileCount, 4)
    }

    function test_acceptDisabledWithoutFile() {
        const d = openDialog()
        const accept = findChild(d.contentItem, "fileDialogAccept")
        verify(!accept.enabled)
        list(d).model.select(rowOf(d, "fotos"), PFileDialogModel.Replace)   // pasta não conta
        verify(!accept.enabled)
    }

    function test_saveNewFileWithSuffix() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "carta", defaultSuffix: "odt" })
        const field = findChild(d.contentItem, "fileDialogName")
        tryCompare(field, "text", "carta")
        verify(field.activeFocus)
        keyClick(Qt.Key_Return)
        compare(accepted.count, 1)
        compare(d.selectedFile, fileDialogTestDir + "/carta.odt")
    }

    function test_saveAsksBeforeOverwriting() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "notas.txt" })
        const field = findChild(d.contentItem, "fileDialogName")
        tryCompare(field, "text", "notas.txt")
        keyClick(Qt.Key_Return)
        compare(accepted.count, 0, "não aceita sem confirmar")
        verify(d.visible)
        // a confirmação está aberta; confirmar substitui
        const overwrite = findChild(d, "fileDialogOverwrite")
        verify(overwrite !== null)
        tryVerify(() => overwrite.opened)
        overwrite.confirmed()
        compare(accepted.count, 1)
        compare(d.selectedFile, fileDialogTestDir + "/notas.txt")
    }

    function test_saveWithoutConfirmation() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "notas.txt", confirmOverwrite: false })
        tryCompare(findChild(d.contentItem, "fileDialogName"), "text", "notas.txt")
        keyClick(Qt.Key_Return)
        compare(accepted.count, 1)
    }

    function test_saveIntoTypedFolder() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "Projetos" })
        tryCompare(findChild(d.contentItem, "fileDialogName"), "text", "Projetos")
        keyClick(Qt.Key_Return)
        compare(accepted.count, 0)
        tryCompare(d, "folder", fileDialogTestDir + "/Projetos")
    }

    function test_selectFolder() {
        const d = openDialog({ mode: PFileDialog.SelectFolder })
        compare(list(d).count, 2)                         // só pastas
        mouseClick(findChild(d.contentItem, "fileDialogAccept"))
        compare(accepted.count, 1)
        compare(d.selectedFile, fileDialogTestDir)        // nada marcado: a pasta atual
    }

    function test_selectHighlightedFolder() {
        const d = openDialog({ mode: PFileDialog.SelectFolder })
        list(d).model.select(rowOf(d, "Projetos"), PFileDialogModel.Replace)
        mouseClick(findChild(d.contentItem, "fileDialogAccept"))
        compare(d.selectedFile, fileDialogTestDir + "/Projetos")
    }

    function test_cancelRejects() {
        const d = openDialog()
        list(d).forceActiveFocus()
        keyClick(Qt.Key_Escape)
        tryVerify(() => !d.visible)
        compare(rejected.count, 1)
        compare(accepted.count, 0)
    }

    function test_openAtRemembersLastFolder() {
        const d = createTemporaryObject(dialogC, tc)
        d.openAt(fileDialogTestDir)
        tryVerify(() => d.opened)
        tryVerify(() => list(d) && list(d).count > 0)
        d.folder = fileDialogTestDir + "/fotos"
        tryCompare(d, "folder", fileDialogTestDir + "/fotos")
        d.close()
        tryVerify(() => !d.visible)
        d.openAt(fileDialogTestDir)                       // segunda vez: fica na última pasta
        tryVerify(() => d.opened)
        compare(d.folder, fileDialogTestDir + "/fotos")
    }

    function test_cancelButtonRejects() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "x" })
        tryCompare(findChild(d.contentItem, "fileDialogName"), "text", "x")
        keyClick(Qt.Key_Escape)                           // com o foco no campo de nome
        tryVerify(() => !d.visible)
        compare(rejected.count, 1)
    }

    function test_contentCreatedOnFirstOpen() {
        const d = createTemporaryObject(dialogC, tc)
        compare(d.contentItem.item, null)
    }
}
