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
        tryCompare(accepted, "count", 1)                  // salvar espera a consulta ao disco (0.1.4)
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
        tryCompare(accepted, "count", 1)                  // salvar espera a consulta ao disco (0.1.4)
        verify(!findChild(d, "fileDialogOverwrite").visible)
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

    // ---------- Durante a leitura de uma pasta (0.1.4) ----------
    // O resultado de uma leitura só chega pela fila de eventos. Teclado e mouse são enviados
    // por fileDialogTest.sendKey/sendClick, que não rodam essa fila: logo depois de mudar de
    // pasta, o diálogo está sempre no estado "lendo", qualquer que seja a velocidade do disco.
    function key(item, k, mods, text) { fileDialogTest.sendKey(item, k, mods || 0, text || "") }
    function click(item, n) { fileDialogTest.sendClick(item, n || 1) }
    function acceptButton(d) { return findChild(d.contentItem, "fileDialogAccept") }
    // Arquivos criados pelos testes saem sempre, mesmo quando um teste falha no meio
    function cleanup() {
        fileDialogTest.removePath(fileDialogTestDir + "/criado-depois.txt")
        fileDialogTest.removePath(fileDialogTestDir + "/Nova pasta")
    }
    function nameField(d) { return findChild(d.contentItem, "fileDialogName") }
    function overwriteOf(d) { return findChild(d, "fileDialogOverwrite") }

    function test_openBlockedWhileLoading() {
        const d = openDialog()
        const l = list(d)
        const accept = acceptButton(d)
        l.model.select(rowOf(d, "notas.txt"), PFileDialogModel.Replace)
        l.currentIndex = rowOf(d, "notas.txt")
        verify(accept.enabled)

        l.model.folder = fileDialogTestDir + "/Projetos"  // começa a ler outra pasta
        verify(l.model.loading)
        compare(l.count, 0)                               // nada da pasta anterior
        compare(l.model.selectedFileCount, 0)
        verify(!accept.enabled)
        key(l, Qt.Key_Return)                             // Enter na lista
        click(accept)                                     // botão
        d._accept()                                       // confirmação direta
        d._openEntry(0)                                   // duplo clique / Enter numa entrada
        key(l, Qt.Key_Down)
        key(l, Qt.Key_N, 0, "n")                          // digitar para achar
        verify(l.model.loading, "o estado continua o mesmo durante as verificações")
        compare(l.currentIndex, -1)
        compare(accepted.count, 0)
        compare(d.selectedFiles.length, 0)
        verify(d.visible)

        tryVerify(() => !l.model.loading, 5000)
        compare(l.count, 1)                               // Site
        compare(l.model.get(0).name, "Site")
        verify(!accept.enabled)                           // pasta não é arquivo
        compare(accepted.count, 0)
    }

    function test_doubleClickDuringLoadingDoesNothing() {
        const d = openDialog()
        const l = list(d)
        const entry = l.itemAtIndex(rowOf(d, "Projetos"))
        verify(entry !== null)
        l.model.folder = fileDialogTestDir + "/fotos"     // começa a ler
        verify(l.model.loading)
        click(entry, 2)                                   // duplo clique numa linha que ficou para trás
        compare(d.folder, fileDialogTestDir + "/fotos")
        compare(accepted.count, 0)
        tryVerify(() => !l.model.loading, 5000)
        compare(d.folder, fileDialogTestDir + "/fotos")
    }

    function test_multipleSelectionClearedWhenFolderChanges() {
        const d = openDialog({ multiple: true })
        const l = list(d)
        key(l, Qt.Key_A, Qt.ControlModifier)
        compare(l.model.selectedFileCount, 4)
        l.model.folder = fileDialogTestDir + "/fotos"
        compare(l.model.selectedFileCount, 0)
        key(l, Qt.Key_A, Qt.ControlModifier)              // Ctrl+A durante a leitura: nada
        compare(l.model.selectedCount, 0)
        tryVerify(() => !l.model.loading, 5000)
        compare(l.model.selectedCount, 0)
        click(acceptButton(d))
        compare(accepted.count, 0)
    }

    function test_saveBlockedWhileLoading() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "notas.txt" })
        const field = nameField(d)
        tryCompare(field, "text", "notas.txt")
        const l = list(d)
        l.model.folder = fileDialogTestDir + "/Projetos"  // "notas.txt" não existe lá
        verify(l.model.loading)
        verify(!acceptButton(d).enabled)
        key(field, Qt.Key_Return)                         // Enter no campo de nome
        d._accept()
        verify(!l.model.checking, "nem consulta o disco durante a leitura")
        compare(accepted.count, 0)
        verify(!overwriteOf(d).visible)

        tryVerify(() => !l.model.loading, 5000)
        key(field, Qt.Key_Return)
        tryCompare(accepted, "count", 1)                  // sem pergunta: não existe em Projetos
        compare(d.selectedFile, fileDialogTestDir + "/Projetos/notas.txt")
    }

    function test_overwriteCheckIgnoresFilters() {
        // "notas.txt" escondido pelo filtro de imagens; ".oculto" escondido por ser oculto
        // (sem filtro, porque com o filtro de imagens o nome ganharia a extensão ".png")
        const cases = [{ name: "notas.txt", filters: ["Imagens (*.png *.jpg)"] },
                       { name: ".oculto", filters: [] }]
        for (const c of cases) {
            const name = c.name
            const d = openDialog({ mode: PFileDialog.Save, fileName: name, nameFilters: c.filters })
            const field = nameField(d)
            tryCompare(field, "text", name)
            verify(rowOf(d, name) < 0)                    // não aparece na lista
            key(field, Qt.Key_Return)
            compare(accepted.count, 0, "pergunta antes de substituir " + name)
            const overwrite = overwriteOf(d)
            tryVerify(() => overwrite.opened)
            overwrite.confirmed()
            compare(accepted.count, 1)
            compare(d.selectedFile, fileDialogTestDir + "/" + name)
        }
    }

    function test_selectFolderBlockedWhileLoading() {
        const d = openDialog({ mode: PFileDialog.SelectFolder })
        const l = list(d)
        const accept = acceptButton(d)
        l.model.select(rowOf(d, "fotos"), PFileDialogModel.Replace)
        verify(accept.enabled)
        l.model.folder = fileDialogTestDir + "/Projetos"
        verify(!accept.enabled)
        click(accept)
        d._accept()
        key(l, Qt.Key_Return)
        compare(accepted.count, 0)

        tryVerify(() => !l.model.loading, 5000)
        verify(accept.enabled)
        click(accept)
        compare(accepted.count, 1)
        compare(d.selectedFile, fileDialogTestDir + "/Projetos")   // a pasta nova, não "fotos"
    }

    function test_rapidNavigationEndsInLastFolder() {
        const d = openDialog()
        const l = list(d)
        l.model.folder = fileDialogTestDir + "/Projetos"
        l.model.folder = fileDialogTestDir + "/fotos"
        l.model.folder = fileDialogTestDir + "/Projetos/Site"
        l.model.folder = fileDialogTestDir
        compare(l.count, 0)
        tryVerify(() => !l.model.loading, 5000)
        wait(300)                                         // leituras antigas terminam e são descartadas
        compare(d.folder, fileDialogTestDir)
        compare(l.count, 6)
        compare(l.model.get(0).name, "fotos")
    }

    function test_navigationKeysStillWorkWhileLoading() {
        const d = openDialog()
        const l = list(d)
        l.model.folder = fileDialogTestDir + "/Projetos"
        verify(l.model.loading)
        key(l, Qt.Key_Backspace)                          // voltar continua permitido
        compare(d.folder, fileDialogTestDir)
        key(l, Qt.Key_Escape)                             // e cancelar também
        tryVerify(() => !d.visible)
        compare(rejected.count, 1)
        compare(accepted.count, 0)
    }

    // ---------- Sobrescrita ligada à leitura e consulta fora da linha da interface ----------
    // Abre a pergunta de sobrescrita para "notas.txt" na pasta de exemplo
    function askOverwrite() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "notas.txt" })
        const field = nameField(d)
        tryCompare(field, "text", "notas.txt")
        key(field, Qt.Key_Return)
        const overwrite = overwriteOf(d)
        tryVerify(() => overwrite.opened)
        compare(accepted.count, 0)
        return d
    }

    function test_overwriteInvalidatedByNavigation() {
        const d = askOverwrite()
        const overwrite = overwriteOf(d)
        list(d).model.folder = fileDialogTestDir + "/Projetos"   // outra leitura
        verify(!overwrite.visible, "a pergunta fecha sozinha")
        overwrite.confirmed()                             // confirmação antiga chegando depois
        compare(accepted.count, 0)
        list(d).model.folder = fileDialogTestDir          // voltar à mesma pasta não a ressuscita
        tryVerify(() => !list(d).model.loading, 5000)
        overwrite.confirmed()
        compare(accepted.count, 0)
        verify(d.visible)
    }

    function test_overwriteInvalidatedByReload() {
        const d = askOverwrite()
        const overwrite = overwriteOf(d)
        list(d).model.reload()                            // mesma pasta, leitura nova
        verify(!overwrite.visible)
        overwrite.confirmed()
        compare(accepted.count, 0)
        tryVerify(() => !list(d).model.loading, 5000)
        overwrite.confirmed()
        compare(accepted.count, 0)
    }

    function test_overwriteInvalidatedByClosing() {
        const d = askOverwrite()
        const overwrite = overwriteOf(d)
        d.close()
        tryVerify(() => !d.visible)
        verify(!overwrite.visible)
        overwrite.confirmed()
        compare(accepted.count, 0)
        compare(rejected.count, 1)
        // reabrir também não aproveita a pergunta antiga
        d.open()
        tryVerify(() => d.opened)
        tryVerify(() => !list(d).model.loading, 5000)
        overwrite.confirmed()
        compare(accepted.count, 0)
    }

    function test_overwriteStillWorksNormally() {
        const d = askOverwrite()
        overwriteOf(d).confirmed()
        compare(accepted.count, 1)
        compare(d.selectedFile, fileDialogTestDir + "/notas.txt")
    }

    function test_noConfirmationWhileCheckingName() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "notas.txt" })
        const field = nameField(d)
        tryCompare(field, "text", "notas.txt")
        const l = list(d)
        key(field, Qt.Key_Return)                         // começa a consulta ao disco
        verify(l.model.checking)
        verify(!acceptButton(d).enabled)
        key(field, Qt.Key_Return)                         // repetir durante a consulta: ignorado
        click(acceptButton(d))
        d._accept()
        verify(l.model.checking)
        compare(accepted.count, 0)
        verify(!overwriteOf(d).visible)
        tryVerify(() => overwriteOf(d).opened, 5000)      // uma única pergunta, depois da resposta
        verify(!l.model.checking)
        compare(accepted.count, 0)
    }

    function test_checkDiscardedWhenFolderChanges() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "notas.txt" })
        const field = nameField(d)
        tryCompare(field, "text", "notas.txt")
        const l = list(d)
        key(field, Qt.Key_Return)
        verify(l.model.checking)
        l.model.folder = fileDialogTestDir + "/Projetos"  // navega antes da resposta
        verify(!l.model.checking)
        tryVerify(() => !l.model.loading, 5000)
        wait(300)                                         // a resposta antiga chega e é ignorada
        verify(!overwriteOf(d).visible)
        compare(accepted.count, 0)
        verify(d.visible)
    }

    function test_checkDiscardedWhenNameChanges() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "notas.txt" })
        const field = nameField(d)
        tryCompare(field, "text", "notas.txt")
        key(field, Qt.Key_Return)
        verify(list(d).model.checking)
        key(field, Qt.Key_X, 0, "x")                      // o usuário continua digitando
        verify(!list(d).model.checking)
        wait(300)
        verify(!overwriteOf(d).visible)
        compare(accepted.count, 0)
    }

    function test_checkDiscardedWhenClosing() {
        const d = openDialog({ mode: PFileDialog.Save, fileName: "notas.txt" })
        const field = nameField(d)
        tryCompare(field, "text", "notas.txt")
        key(field, Qt.Key_Return)
        verify(list(d).model.checking)
        d.close()
        verify(!list(d).model.checking)
        wait(300)
        verify(!overwriteOf(d).visible)
        compare(accepted.count, 0)
        compare(rejected.count, 1)
    }

    function test_checkSeesFilesCreatedAfterReading() {
        const created = fileDialogTestDir + "/criado-depois.txt"
        const d = openDialog({ mode: PFileDialog.Save, fileName: "criado-depois.txt" })
        const field = nameField(d)
        tryCompare(field, "text", "criado-depois.txt")
        verify(fileDialogTest.createFile(created))        // aparece depois da leitura
        key(field, Qt.Key_Return)
        tryVerify(() => overwriteOf(d).opened, 5000)      // o disco avisa que já existe
        compare(accepted.count, 0)
        fileDialogTest.removePath(created)
    }

    function test_checkEntersFolderCreatedAfterReading() {
        const created = fileDialogTestDir + "/Nova pasta"
        const d = openDialog({ mode: PFileDialog.Save, fileName: "Nova pasta" })
        const field = nameField(d)
        tryCompare(field, "text", "Nova pasta")
        verify(fileDialogTest.createFolder(created))
        key(field, Qt.Key_Return)
        tryCompare(d, "folder", created, 5000)            // é uma pasta: entra nela
        compare(accepted.count, 0)
        d.close()
        tryVerify(() => !d.visible)
        fileDialogTest.removePath(created)
    }

    function test_contentCreatedOnFirstOpen() {
        const d = createTemporaryObject(dialogC, tc)
        compare(d.contentItem.item, null)
    }
}
