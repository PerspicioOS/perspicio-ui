import QtQuick
import QtTest
import Perspicio.UI

TestCase {
    id: tc
    name: "Controls"
    width: 600
    height: 400
    visible: true
    when: windowShown

    Component { id: pill; PillButton { text: "Apagar" } }
    Component { id: toolbar; ToolbarButton { glyph: "‹"; accessibleName: "Voltar" } }
    Component { id: toast; Toast {} }
    Component { id: progress; GlassProgressBar { width: 200 } }
    Component { id: dot; WindowControlButton { dotColor: "red" } }
    SignalSpy { id: spy; signalName: "clicked" }

    function test_pillSize() {
        const b = createTemporaryObject(pill, tc)
        compare(b.height, 36)
        compare(b.radius, 18)
        verify(b.width > 36)
    }

    function test_pillClickAndKeyboard() {
        const b = createTemporaryObject(pill, tc)
        spy.clear(); spy.target = b
        mouseClick(b)
        compare(spy.count, 1)
        b.forceActiveFocus()
        keyClick(Qt.Key_Space)
        keyClick(Qt.Key_Return)
        compare(spy.count, 3)
    }

    function test_disabledDoesNotFire() {
        const b = createTemporaryObject(pill, tc, { enabled: false })
        spy.clear(); spy.target = b
        mouseClick(b)
        b.forceActiveFocus()
        keyClick(Qt.Key_Space)
        compare(spy.count, 0)
    }

    function test_toolbarButton() {
        const b = createTemporaryObject(toolbar, tc)
        compare(b.width, 34)
        compare(b.radius, 10)
        compare(b.Accessible.name, "Voltar")
        b.enabled = false
        fuzzyCompare(b.opacity, 0.35, 0.001)
    }

    function test_windowControlButton() {
        const d = createTemporaryObject(dot, tc)
        compare(d.width, 14)
        fuzzyCompare(d.opacity, 0.85, 0.001)
    }

    function test_toast() {
        const t = createTemporaryObject(toast, tc, { timeout: 100 })
        verify(!t.shown)
        t.show("Olá")
        verify(t.shown)
        compare(t.text, "Olá")
        tryVerify(() => !t.shown, 1000)
    }

    function test_progress() {
        const p = createTemporaryObject(progress, tc, { value: 0.5 })
        verify(!p.indeterminate)
        p.value = -1
        verify(p.indeterminate)
    }
}
