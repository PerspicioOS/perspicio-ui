import QtQuick
import QtTest
import Perspicio.UI

// Comportamentos de economia introduzidos na 0.1.1
TestCase {
    id: tc
    name: "Performance"
    width: 600
    height: 400
    visible: true
    when: windowShown

    Component { id: barC; GlassProgressBar { width: 200; value: -1 } }
    Component { id: hiddenBarC; Item { visible: false; property alias bar: b; GlassProgressBar { id: b; width: 200; value: -1 } } }
    Component { id: pillC; PillButton { text: "OK" } }
    Component { id: toolC; ToolbarButton { glyph: "‹" } }
    Component { id: itemC; SidebarItem { width: 200; text: "Pasta" } }
    Component { id: confirmC; ConfirmDialog {} }
    Component { id: aboutC; AboutDialog { appName: "X" } }
    Component { id: inputC; TextInputDialog {} }
    Component { id: menuC; GlassMenu { GlassMenuItem { text: "A" } GlassMenuItem { text: "B" } } }
    Component { id: emptyC; Item { visible: false; property alias state: e
        EmptyState { id: e; width: 300; height: 200; iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='8' height='8'/>"; title: "T" } } }

    function test_indeterminateAnimatesWhenVisible() {
        const p = createTemporaryObject(barC, tc)
        const inner = p.children[0]
        const x0 = inner.x
        tryVerify(() => inner.x !== x0, 1000, "a barra visível deve se mover")
    }

    function test_indeterminateStopsWhenHidden() {
        const holder = createTemporaryObject(hiddenBarC, tc)
        const inner = holder.bar.children[0]
        wait(300)
        compare(inner.x, 0)
        holder.visible = true
        tryVerify(() => inner.x !== 0, 1000, "volta a animar quando aparece")
        holder.visible = false
        tryCompare(inner, "x", 0, 500)
    }

    function test_focusRingCreatedOnDemand() {
        for (const comp of [pillC, toolC, itemC]) {
            const b = createTemporaryObject(comp, tc)
            compare(b._focusRing, null)
            b.forceActiveFocus()
            verify(b._focusRing !== null)
            verify(b._focusRing.visible)
            compare(b._focusRing.radius, b.radius + 3)
            tc.forceActiveFocus()
            verify(!b._focusRing.visible)
        }
    }

    function test_dialogContentLoadsOnFirstOpen() {
        for (const comp of [confirmC, aboutC, inputC]) {
            const d = createTemporaryObject(comp, tc)
            compare(d.contentItem.item, null, "nada criado antes de abrir")
            d.open()
            tryVerify(() => d.opened)
            verify(d.contentItem.item !== null)
            d.close()
            tryVerify(() => !d.visible)
            verify(d.contentItem.item !== null, "mantido depois de fechar")
        }
    }

    function test_textInputTextSync() {
        const d = createTemporaryObject(inputC, tc)
        d.openWith("Renomear", "a.txt", "OK", false)
        tryVerify(() => d.opened)
        const f = findChild(d.contentItem, "textInputField")
        compare(f.text, "a.txt")
        f.selectAll()
        keyClick(Qt.Key_B)
        compare(d.text, "b")
        d.close()
        d.openWith("Renomear", "c.txt", "OK", false)
        tryVerify(() => d.opened)
        compare(f.text, "c.txt")
    }

    function test_menuItemsHaveNoIndicatorOrClip() {
        const m = createTemporaryObject(menuC, tc)
        const it = m.itemAt(0)
        compare(it.indicator, null)
        compare(it.clip, false)
    }

    function test_emptyStateIconLoadsWhenShown() {
        const h = createTemporaryObject(emptyC, tc)
        const img = findChild(h.state, "emptyStateIcon")
        compare(img.source.toString(), "")
        h.visible = true
        verify(img.source.toString() !== "")
        h.visible = false
        verify(img.source.toString() !== "", "fica carregado depois de mostrado")
    }
}
