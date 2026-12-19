import QtQuick
import Perspicio.UI

// Componentes pedidos para a 0.1.0 que não existem no Fine nem no Iris. Ficam fora do módulo
// até serem aprovados visualmente; todos usam apenas tokens que já existem no Theme.
Page {
    GallerySection {
        title: qsTr("Caixa de seleção")
        proposal: true
        note: qsTr("18 × 18, raio 5. Marcada usa a cor de destaque com ✓.")
        Column {
            spacing: 12
            ProposalCheckBox { text: qsTr("Mostrar arquivos ocultos") }
            ProposalCheckBox { text: qsTr("Repetir para os próximos itens"); checked: true }
        }
    }
    GallerySection {
        title: qsTr("Botão de alternância")
        proposal: true
        note: qsTr("Trilho 36 × 20, bolinha branca de 16 que desliza em 150 ms.")
        Column {
            spacing: 12
            ProposalSwitch { text: qsTr("Apresentação de slides em ordem aleatória") }
            ProposalSwitch { text: qsTr("Abrir imagens no Iris"); checked: true }
        }
    }
    GallerySection {
        title: qsTr("Dica de ferramenta")
        proposal: true
        note: qsTr("Pare o mouse sobre um botão por 0,6 s. Fundo de menu, raio 9, texto 12.")
        Row {
            spacing: 6
            ToolbarButton { id: b1; glyph: "‹"; ProposalToolTip { visible: b1hover.hovered; text: qsTr("Voltar (Alt+←)") } HoverHandler { id: b1hover } }
            ToolbarButton { id: b2; glyph: "ⓘ"; ProposalToolTip { visible: b2hover.hovered; text: qsTr("Informações (I)") } HoverHandler { id: b2hover } }
            ToolbarButton { id: b3; glyph: "⤢"; ProposalToolTip { visible: b3hover.hovered; text: qsTr("Tela cheia (F11)") } HoverHandler { id: b3hover } }
        }
    }
    GallerySection {
        title: qsTr("Informação, alerta e erro")
        proposal: true
        note: qsTr("Mesmo formato do ConfirmDialog, com um selo de 32 px e um único botão.")
        Row {
            spacing: 8
            PillButton { text: qsTr("Informação…"); onClicked: msg.show("info", qsTr("Cópia concluída"), qsTr("Os 3 itens foram copiados para Documentos.")) }
            PillButton { text: qsTr("Alerta…"); onClicked: msg.show("warning", qsTr("Pouco espaço no disco"), qsTr("Restam 1,2 GB livres no pendrive.")) }
            PillButton { text: qsTr("Erro…"); onClicked: msg.show("error", qsTr("Não foi possível copiar"), qsTr("Você não tem permissão para gravar nesta pasta.")) }
        }
    }
    ProposalMessageDialog { id: msg }
}
