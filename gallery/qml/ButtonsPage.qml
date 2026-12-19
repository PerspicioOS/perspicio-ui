import QtQuick
import Perspicio.UI

Page {
    GallerySection {
        title: "PillButton"
        note: qsTr("Botão padrão, de destaque (primary) e de perigo (primary + danger). Altura 36, totalmente arredondado. Tab dá o foco; Espaço ou Enter acionam.")
        Flow {
            width: parent.width; spacing: 8
            PillButton { text: qsTr("Cancelar") }
            PillButton { text: qsTr("Renomear"); primary: true }
            PillButton { text: qsTr("Apagar"); primary: true; danger: true }
            PillButton { text: qsTr("Desabilitado"); enabled: false }
        }
    }
    GallerySection {
        title: "ToolbarButton"
        note: qsTr("Botão de barra de ferramentas e botão de ícone: 34 × 34, raio 10, transparente até o mouse passar. Desabilitado fica com opacidade 0,35.")
        Row {
            spacing: 6
            ToolbarButton { glyph: "‹"; accessibleName: qsTr("Voltar") }
            ToolbarButton { glyph: "›"; accessibleName: qsTr("Avançar"); enabled: false }
            ToolbarButton { glyph: "↑"; accessibleName: qsTr("Pasta acima") }
            ToolbarButton { glyph: "▦"; accessibleName: qsTr("Grade") }
            ToolbarButton { glyph: "ⓘ"; accessibleName: qsTr("Informações") }
            ToolbarButton { glyph: "⋯"; accessibleName: qsTr("Mais opções") }
        }
    }
    GallerySection {
        title: "WindowControls"
        note: qsTr("Minimizar, maximizar/restaurar e fechar. Ø 14, espaçamento 8, opacidade 0,85 que vai a 1 com o mouse. Os desta página agem nesta janela.")
        WindowControls {}
    }
    GallerySection {
        title: qsTr("Foco pelo teclado")
        proposal: true
        note: qsTr("Contorno de 2 px na cor de destaque, 3 px fora do controle. Só aparece quando o foco chega pelo Tab, nunca com o mouse. Clique aqui e aperte Tab para ver.")
        Row {
            spacing: 14
            PillButton { id: focused; text: qsTr("Com foco") }
            ToolbarButton { glyph: "↑" }
            PillButton { text: qsTr("Confirmar"); primary: true }
        }
    }
}
