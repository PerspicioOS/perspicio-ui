// Cena de medição: um app típico do Perspicio (barra lateral, barra de título, menus,
// diálogos, aviso, cartão de progresso, estado vazio com ícone, página escondida).
import QtQuick
import QtQuick.Layouts
import Perspicio.UI

GlassWindow {
    id: win
    visible: true
    width: 1100; height: 700
    title: "perf"
    property bool hiddenBusy: variant === "busy"

    RowLayout {
        anchors.fill: parent
        spacing: 0
        Sidebar {
            title: "Perf"
            cornerRadius: win.innerCornerRadius
            Layout.preferredWidth: Theme.sidebarWidth
            Layout.fillHeight: true
            Repeater { model: 6; SidebarItem { required property int index; text: "Lugar " + index; iconSource: iconUrl; current: index === 0 } }
            SidebarSection { text: "Dispositivos" }
            SidebarItem { text: "Pendrive"; iconSource: iconUrl; acceptDrops: true }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0
            TitleBar {
                ToolbarButton { glyph: "‹"; accessibleName: "Voltar" }
                ToolbarButton { glyph: "›"; accessibleName: "Avançar"; enabled: false }
                ToolbarButton { glyph: "↑"; accessibleName: "Acima" }
                Text { Layout.fillWidth: true; text: "Documentos"; color: Theme.text; font.pixelSize: Theme.fontTitle }
                SearchField { placeholderText: "Buscar" }
                GlassSlider { Layout.preferredWidth: 84; from: 36; to: 144; value: 60 }
                ToolbarButton { id: more; glyph: "⋯"; accessibleName: "Mais" }
            }
            Item {
                Layout.fillWidth: true; Layout.fillHeight: true
                Flow {
                    x: 20; y: 20; width: parent.width - 40; spacing: 8
                    Repeater { model: 24; PillButton { required property int index; text: "Ação " + index; primary: index % 5 === 0 } }
                }
                // página escondida (outra aba): estado vazio com ícone e progresso indeterminado
                Item {
                    visible: false
                    EmptyState { width: 400; height: 300; iconSource: iconUrl; title: "Nada aqui"; message: "Abra algo."; actionText: "Abrir" }
                    GlassProgressBar { width: 300; value: -1; running: win.hiddenBusy }
                }
                ProgressCard { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 20; shown: false; value: -1; text: "Copiando" }
                Toast { id: toast; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 94 }
            }
        }
    }

    GlassMenu {
        id: menu
        Repeater { model: 0 }
        GlassMenuItem { text: "Abrir" }
        GlassMenu { title: "Abrir com"; GlassMenuItem { text: "Editor" } GlassMenuItem { text: "Outro…" } }
        GlassMenuSeparator {}
        GlassMenuItem { text: "Copiar" } GlassMenuItem { text: "Recortar" } GlassMenuItem { text: "Colar"; enabled: false }
        GlassMenuSeparator {}
        GlassMenuItem { text: "Renomear…" } GlassMenuItem { text: "Duplicar" } GlassMenuItem { text: "Compactar" }
        GlassMenuItem { text: "Escondido"; visible: false }
        GlassMenuSeparator {}
        GlassMenuItem { text: "Propriedades" } GlassMenuItem { text: "Mover para a lixeira" }
    }
    GlassMenu {
        id: menu2
        GlassMenuItem { text: "Preferências" } GlassMenuItem { text: "Atalhos" } GlassMenuSeparator {} GlassMenuItem { text: "Sobre" }
    }
    function openMenu() { menu.popup(300, 120) }
    function openAbout() { about.open() }
    ConfirmDialog { id: confirm }
    ConfirmDialog { id: confirm2; danger: false }
    TextInputDialog { id: input }
    AboutDialog { id: about; appName: "Perf"; version: "1.0"; iconSource: iconUrl; description: "Teste"; details: "Sem anúncios." }
}
