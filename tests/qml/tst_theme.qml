import QtQuick
import QtTest
import Perspicio.UI

// Garante que os valores do tema continuam iguais aos aprovados no Fine 0.1.3 / Iris 0.1.0.
TestCase {
    id: tc
    name: "Theme"

    function fuzzy(a, b) { return Math.abs(a - b) < 0.002 }
    function sameColor(c, r, g, b, a) {
        return fuzzy(c.r, r) && fuzzy(c.g, g) && fuzzy(c.b, b) && fuzzy(c.a, a)
    }
    function cleanup() {
        Theme.scheme = "system"
        Theme.blur = false
        Theme.reduceMotion = false
        Theme.reduceTransparency = false
    }

    function test_measures() {
        compare(Theme.radius, 18)
        compare(Theme.itemRadius, 10)
        compare(Theme.dialogRadius, 20)
        compare(Theme.menuRadius, 14)
        compare(Theme.menuItemRadius, 9)
        compare(Theme.fieldRadius, 14)
        compare(Theme.searchRadius, 17)
        compare(Theme.toolbarHeight, 56)
        compare(Theme.sidebarWidth, 220)
        compare(Theme.sidebarItemHeight, 38)
        compare(Theme.toolbarButtonSize, 34)
        compare(Theme.buttonHeight, 36)
        compare(Theme.fieldHeight, 42)
        compare(Theme.menuWidth, 230)
        compare(Theme.menuItemHeight, 36)
        compare(Theme.windowControlSize, 14)
        compare(Theme.resizeMargin, 6)
    }

    function test_typography() {
        compare([Theme.fontCaption, Theme.fontSmall, Theme.fontBody, Theme.fontLarge,
                 Theme.fontTitle, Theme.fontHeader], [12, 13, 14, 15, 17, 20])
    }

    function test_darkColors() {
        Theme.scheme = "dark"
        verify(Theme.dark)
        verify(sameColor(Theme.windowBg, 0.09, 0.10, 0.12, 0.95))
        verify(sameColor(Theme.sidebarBg, 1, 1, 1, 0.05))
        verify(sameColor(Theme.hover, 1, 1, 1, 0.08))
        verify(sameColor(Theme.border, 1, 1, 1, 0.12))
        verify(sameColor(Theme.fieldBg, 1, 1, 1, 0.07))
        verify(sameColor(Theme.menuBg, 0.13, 0.14, 0.17, 0.98))
        compare(Theme.text.toString(), "#f2f3f5")
        compare(Theme.subtext.toString(), "#a3a7b0")
        fuzzyCompare(Theme.selected.a, 0.38, 0.002)
    }

    function test_lightColors() {
        Theme.scheme = "light"
        verify(!Theme.dark)
        verify(sameColor(Theme.windowBg, 0.97, 0.97, 0.98, 0.95))
        verify(sameColor(Theme.sidebarBg, 0, 0, 0, 0.035))
        verify(sameColor(Theme.hover, 0, 0, 0, 0.06))
        verify(sameColor(Theme.border, 0, 0, 0, 0.10))
        verify(sameColor(Theme.fieldBg, 0, 0, 0, 0.05))
        verify(sameColor(Theme.menuBg, 0.99, 0.99, 1.00, 0.98))
        compare(Theme.text.toString(), "#1c1d21")
        compare(Theme.subtext.toString(), "#6b6f78")
        fuzzyCompare(Theme.selected.a, 0.22, 0.002)
    }

    function test_glass() {
        Theme.scheme = "dark"
        Theme.blur = true
        fuzzyCompare(Theme.windowBg.a, 0.74, 0.002)
        Theme.reduceTransparency = true
        fuzzyCompare(Theme.windowBg.a, 0.95, 0.002)
        Theme.reduceTransparency = false
        Theme.blur = false
        fuzzyCompare(Theme.windowBg.a, 0.95, 0.002)
    }

    Component { id: glassWindow; GlassWindow { width: 200; height: 150; visible: false } }

    function test_localWindowBackground() {
        Theme.scheme = "dark"
        // Theme.blur ainda existe para os apps antigos, mas não deve clarear a
        // moldura de uma GlassWindow cuja própria superfície não tem desfoque.
        const win = createTemporaryObject(glassWindow, tc)
        verify(win !== null)
        verify(!win.blurAvailable)
        Theme.blur = true
        fuzzyCompare(Theme.windowBg.a, 0.74, 0.002)
        fuzzyCompare(win.frameColor.a, 0.95, 0.002)
        fuzzyCompare(Theme.windowBackground(true).a, 0.74, 0.002)
        Theme.reduceTransparency = true
        fuzzyCompare(Theme.windowBackground(true).a, 0.95, 0.002)
        Theme.scheme = "light"
        verify(sameColor(win.frameColor, 0.97, 0.97, 0.98, 0.95))
    }

    function test_fixedColors() {
        compare(Theme.danger.toString(), "#e5484d")
        compare(Theme.windowMinimize.toString(), "#febc2e")
        compare(Theme.windowMaximize.toString(), "#28c840")
        compare(Theme.windowClose.toString(), "#ff5f57")
        fuzzyCompare(Theme.scrim.a, 0.30, 0.002)
    }

    function test_reduceMotion() {
        compare(Theme.durationPress, 80)
        compare(Theme.durationFade, 150)
        compare(Theme.durationPanel, 160)
        compare(Theme.durationNav, 180)
        Theme.reduceMotion = true
        compare(Theme.durationPress, 0)
        compare(Theme.durationFade, 0)
        compare(Theme.durationPanel, 0)
        compare(Theme.durationNav, 0)
    }
}
