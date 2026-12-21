import QtQuick
import QtQuick.Controls.Basic
import QtTest
import Perspicio.UI

TestCase {
    id: tc
    name: "Dialogs"
    width: 800
    height: 600
    visible: true
    when: windowShown

    Component { id: confirmC; ConfirmDialog {} }
    Component { id: inputC; TextInputDialog {} }
    Component { id: aboutC; AboutDialog { appName: "Fine"; version: "0.1.3" } }
    SignalSpy { id: confirmed; signalName: "confirmed" }
    SignalSpy { id: submitted; signalName: "submitted" }

    function test_confirm() {
        const d = createTemporaryObject(confirmC, tc)
        verify(d.danger)
        confirmed.target = d; confirmed.clear()
        d.openWith("Apagar?", "Sem volta", "Apagar")
        tryVerify(() => d.opened)
        compare(d.title, "Apagar?")
        compare(d.width, 400)
        d.confirmed()
        compare(confirmed.count, 1)
    }

    function test_inputSelectsBaseName() {
        const d = createTemporaryObject(inputC, tc)
        d.openWith("Renomear", "relatório.pdf", "Renomear", false)
        tryVerify(() => d.opened)
        compare(d.width, 380)
        compare(d.text, "relatório.pdf")
        // o campo é o segundo item da coluna
        const field = findChild(d.contentItem, "textInputField")
        tryCompare(field, "selectedText", "relatório")
    }

    function test_inputSelectsAllForFolders() {
        const d = createTemporaryObject(inputC, tc)
        d.openWith("Renomear pasta", "Fotos.2024", "Renomear", true)
        tryVerify(() => d.opened)
        tryCompare(findChild(d.contentItem, "textInputField"), "selectedText", "Fotos.2024")
    }

    function test_inputSubmitTrims() {
        const d = createTemporaryObject(inputC, tc)
        submitted.target = d; submitted.clear()
        d.openWith("Nova pasta", "  Projetos  ", "Criar", true)
        tryVerify(() => d.opened)
        d.submit()
        compare(submitted.count, 1)
        compare(submitted.signalArguments[0][0], "Projetos")
    }

    function test_inputRejectsEmpty() {
        const d = createTemporaryObject(inputC, tc)
        submitted.target = d; submitted.clear()
        d.openWith("Nova pasta", "   ", "Criar", true)
        tryVerify(() => d.opened)
        d.submit()
        compare(submitted.count, 0)
        verify(d.opened)
    }

    function test_about() {
        const d = createTemporaryObject(aboutC, tc)
        compare(d.width, 340)
        compare(d.padding, 24)
    }
}
