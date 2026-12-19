import QtQuick
import Perspicio.UI

Page {
    function pct(c) { return (Math.round(c.a * 1000) / 10).toLocaleString(Qt.locale("pt_BR")) + "%" }

    GallerySection {
        title: qsTr("Superfícies")
        note: qsTr("Valores do tema %1. Use os botões da barra para alternar entre claro e escuro.").arg(Theme.dark ? qsTr("escuro") : qsTr("claro"))
        Flow {
            width: parent.width; spacing: 16
            Swatch { swatch: Theme.windowBg;  name: "windowBg";  value: qsTr("fundo da janela · ") + pct(Theme.windowBg) }
            Swatch { swatch: Theme.sidebarBg; name: "sidebarBg"; value: qsTr("barra lateral · ") + pct(Theme.sidebarBg) }
            Swatch { swatch: Theme.menuBg;    name: "menuBg";    value: qsTr("menus, diálogos, painéis · ") + pct(Theme.menuBg) }
            Swatch { swatch: Theme.fieldBg;   name: "fieldBg";   value: qsTr("campos e botões · ") + pct(Theme.fieldBg) }
            Swatch { swatch: Theme.border;    name: "border";    value: qsTr("bordas e linhas · ") + pct(Theme.border) }
            Swatch { swatch: Theme.scrim;     name: "scrim";     value: qsTr("fundo atrás das janelinhas · 30%") }
        }
    }
    GallerySection {
        title: qsTr("Destaque, seleção e estados de interação")
        note: qsTr("A cor de destaque vem do sistema (KDE). Seleção = destaque a 38% (escuro) ou 22% (claro).")
        Flow {
            width: parent.width; spacing: 16
            Swatch { swatch: Theme.accent;   name: "accent";   value: qsTr("cor de destaque do sistema") }
            Swatch { swatch: Theme.selected; name: "selected"; value: qsTr("item atual, botão pressionado") }
            Swatch { swatch: Theme.hover;    name: "hover";    value: qsTr("mouse por cima · ") + pct(Theme.hover) }
            Swatch { swatch: Theme.danger;   name: "danger";   value: "#E5484D · " + qsTr("erro, apagar") }
        }
    }
    GallerySection {
        title: qsTr("Texto e botões de janela")
        Flow {
            width: parent.width; spacing: 16
            Swatch { swatch: Theme.text;           name: "text";           value: Theme.dark ? "#F2F3F5" : "#1C1D21" }
            Swatch { swatch: Theme.subtext;        name: "subtext";        value: Theme.dark ? "#A3A7B0" : "#6B6F78" }
            Swatch { swatch: Theme.windowMinimize; name: "windowMinimize"; value: "#FEBC2E" }
            Swatch { swatch: Theme.windowMaximize; name: "windowMaximize"; value: "#28C840" }
            Swatch { swatch: Theme.windowClose;    name: "windowClose";    value: "#FF5F57" }
            Swatch { swatch: Theme.immersiveBg;    name: "immersiveBg";    value: qsTr("tela cheia · #0B0C0E") }
        }
    }
    GallerySection {
        title: qsTr("Estados ao vivo")
        note: qsTr("Passe o mouse e clique: normal → hover → pressionado (selected). Desabilitado: 0,35 nos botões de barra, 0,4 nos itens de menu.")
        Row {
            spacing: 8
            ToolbarButton { glyph: "↑" }
            ToolbarButton { glyph: "↑"; enabled: false }
            PillButton { text: qsTr("Normal") }
            PillButton { text: qsTr("Destaque"); primary: true }
        }
    }
}
