import QtQuick
import QtTest
import Perspicio.UI

TestCase {
    id: tc
    name: "Layouts"
    width: 600
    height: 400
    visible: true
    when: windowShown

    Component { id: emptyC; EmptyState { width: 400; height: 300 } }
    Component { id: itemC; SidebarItem { width: 200; text: "Documentos" } }
    Component { id: sepC; Separator {} }
    SignalSpy { id: spy; signalName: "clicked" }

    function test_emptyCompact() {
        const e = createTemporaryObject(emptyC, tc, { message: "Esta pasta está vazia" })
        verify(e.compact)
        const e2 = createTemporaryObject(emptyC, tc, { title: "Nenhuma imagem aberta", message: "Abra uma imagem." })
        verify(!e2.compact)
    }

    function test_sidebarItem() {
        const i = createTemporaryObject(itemC, tc)
        compare(i.height, 38)
        compare(i.radius, 10)
        compare(i.border.width, 0)
        i.dropHighlight = true
        compare(i.border.width, 2)
        i.dropHighlight = false
        verify(!i.dragOver)
        spy.target = i; spy.clear()
        mouseClick(i)
        i.forceActiveFocus()
        keyClick(Qt.Key_Enter)
        compare(spy.count, 2)
    }

    function test_separator() {
        const s = createTemporaryObject(sepC, tc)
        compare(s.implicitHeight, 1)
        s.vertical = true
        compare(s.implicitWidth, 1)
        compare(s.implicitHeight, 22)
    }
}
