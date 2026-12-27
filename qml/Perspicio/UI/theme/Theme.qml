pragma Singleton
import QtQuick
import Perspicio.UI

// Perspicio UI — tema central (cores, medidas, tipografia, animações).
//
// Todos os valores vêm do código aprovado do Fine 0.1.3 e do Iris 0.1.0. Não invente valores
// novos aqui: proponha-os primeiro (veja docs/phig). Os nomes das cores e medidas originais do
// Fine foram mantidos (windowBg, sidebarBg, hover, selected, border, fieldBg, menuBg, text,
// subtext, accent, danger, radius, itemRadius) para que a migração dos apps seja direta.
QtObject {
    id: root

    property SystemPalette pal: SystemPalette { colorGroup: SystemPalette.Active }

    // Preferências do sistema (animações reduzidas lidas do KDE)
    readonly property SystemPreferences system: SystemPreferences {}

    // ---------- Esquema de cores ----------
    // "system" segue o tema do KDE; "light" e "dark" forçam um dos dois (Gallery, futuras
    // preferências do usuário).
    property string scheme: "system"

    // Ligado pela GlassWindow quando o KWin está desfocando o fundo da janela
    property bool blur: false

    // Acessibilidade: o app ou o usuário podem ligar; reduceMotion começa igual ao do sistema
    property bool reduceMotion: system.reduceMotion
    property bool reduceTransparency: false

    readonly property bool dark: scheme === "dark" ? true
                                : scheme === "light" ? false
                                : pal.window.hslLightness < 0.5
    readonly property color accent: pal.highlight
    readonly property color accentText: pal.highlightedText

    // ---------- Cores (Fine 0.1.3) ----------
    // Fundo translúcido (efeito "vidro"): 74% com desfoque, 95% sem desfoque
    readonly property real glassOpacity: blur && !reduceTransparency ? 0.74 : 0.95
    // Mantém a API Theme.windowBg para os aplicativos existentes; cada GlassWindow
    // usa a disponibilidade da sua própria superfície, não a de outra janela.
    function windowBackground(blurAvailable: bool): color {
        const alpha = blurAvailable && !reduceTransparency ? 0.74 : 0.95
        return dark ? Qt.rgba(0.09, 0.10, 0.12, alpha)
                    : Qt.rgba(0.97, 0.97, 0.98, alpha)
    }
    readonly property color windowBg: windowBackground(blur)
    readonly property color sidebarBg: dark ? Qt.rgba(1, 1, 1, 0.05)
                                            : Qt.rgba(0, 0, 0, 0.035)
    readonly property color hover: dark ? Qt.rgba(1, 1, 1, 0.08)
                                        : Qt.rgba(0, 0, 0, 0.06)
    readonly property color selected: Qt.rgba(accent.r, accent.g, accent.b, dark ? 0.38 : 0.22)
    readonly property color border: dark ? Qt.rgba(1, 1, 1, 0.12)
                                         : Qt.rgba(0, 0, 0, 0.10)
    readonly property color fieldBg: dark ? Qt.rgba(1, 1, 1, 0.07)
                                          : Qt.rgba(0, 0, 0, 0.05)
    // Menus, janelinhas e painéis flutuantes
    readonly property color menuBg: dark ? Qt.rgba(0.13, 0.14, 0.17, 0.98)
                                         : Qt.rgba(0.99, 0.99, 1.00, 0.98)
    // Fundo escurecido atrás das janelinhas (30% de preto)
    readonly property color scrim: Qt.rgba(0, 0, 0, 0.30)

    readonly property color danger: "#E5484D"

    // Pastas (identidade do Fine; ficam aqui para o futuro conjunto de ícones)
    readonly property color folderBack: dark ? "#2A78C4" : "#3189DB"
    readonly property color folderTop: "#7AD0FF"
    readonly property color folderBottom: "#3DA6F7"

    // Texto
    readonly property color text: dark ? "#F2F3F5" : "#1C1D21"
    readonly property color subtext: dark ? "#A3A7B0" : "#6B6F78"

    // Fundo imersivo (tela cheia do Iris) e texto sobre ele, que ignoram o tema claro
    readonly property color immersiveBg: "#0B0C0E"
    readonly property color textOnDark: "#F2F3F5"
    readonly property color subtextOnDark: "#A3A7B0"

    // Botões de janela
    readonly property color windowMinimize: "#FEBC2E"
    readonly property color windowMaximize: "#28C840"
    readonly property color windowClose: "#FF5F57"

    // ---------- Opacidades ----------
    readonly property real opacityDisabled: 0.4          // texto de item de menu desabilitado
    readonly property real opacityDisabledButton: 0.35   // botão de barra desabilitado
    readonly property real opacityControlIdle: 0.85      // botões de janela sem o mouse por cima

    // ---------- Arredondamentos ----------
    readonly property int radius: 18            // janela
    readonly property int itemRadius: 10        // itens, botões de barra
    readonly property int dialogRadius: 20      // janelinhas e painéis flutuantes
    readonly property int menuRadius: 14
    readonly property int menuItemRadius: 9
    readonly property int fieldRadius: 14       // campo de texto
    readonly property int searchRadius: 17      // campo de pesquisa (metade da altura)

    // ---------- Medidas ----------
    readonly property int toolbarHeight: 56
    readonly property int toolbarSpacing: 6
    readonly property int sidebarWidth: 220
    readonly property int sidebarItemHeight: 38
    readonly property int sidebarSectionHeight: 34
    readonly property int toolbarButtonSize: 34
    readonly property int buttonHeight: 36
    readonly property int buttonPadding: 18     // de cada lado do texto do botão
    readonly property int fieldHeight: 42
    readonly property int searchHeight: 34
    readonly property int searchWidth: 180
    readonly property int iconSize: 22          // ícones da barra lateral
    readonly property int menuWidth: 230
    readonly property int menuItemHeight: 36
    readonly property int menuPadding: 6
    readonly property int dialogPadding: 22
    readonly property int resizeMargin: 6
    readonly property int windowControlSize: 14
    readonly property int windowControlSpacing: 8
    readonly property int toastHeight: 46
    readonly property int focusRingWidth: 2

    // ---------- Tipografia (fonte do sistema) ----------
    readonly property int fontCaption: 12
    readonly property int fontSmall: 13
    readonly property int fontBody: 14
    readonly property int fontLarge: 15
    readonly property int fontTitle: 17
    readonly property int fontHeader: 20
    readonly property int fontGlyph: 20         // ícones de texto dos botões de barra
    readonly property int fontMenuArrow: 18

    // ---------- Animações (0 quando as animações estão reduzidas) ----------
    readonly property int durationPress: reduceMotion ? 0 : 80
    readonly property int durationProgress: reduceMotion ? 0 : 100
    readonly property int durationFade: reduceMotion ? 0 : 150
    readonly property int durationPanel: reduceMotion ? 0 : 160
    readonly property int durationNav: reduceMotion ? 0 : 180
    readonly property int durationIndeterminate: 700  // meio ciclo da barra indeterminada
    readonly property int toastTimeout: 4500
}
