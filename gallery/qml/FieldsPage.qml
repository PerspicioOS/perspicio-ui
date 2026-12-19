import QtQuick
import Perspicio.UI

Page {
    GallerySection {
        title: "GlassTextField"
        note: qsTr("Campo das janelinhas: altura 42, raio 14. A borda vira a cor de destaque quando o campo tem foco.")
        Column {
            spacing: 10
            GlassTextField { width: 320; placeholderText: qsTr("Nome da pasta") }
            GlassTextField { width: 320; text: "relatório.pdf" }
        }
    }
    GallerySection {
        title: "SearchField"
        note: qsTr("Campo de pesquisa da barra: 180 × 34, raio 17, texto 13.")
        SearchField { placeholderText: qsTr("Buscar nesta pasta") }
    }
    GallerySection {
        title: "GlassSlider"
        note: qsTr("Controle deslizante fino (zoom dos ícones do Fine). As setas do teclado também movem.")
        Row {
            spacing: 16
            GlassSlider { width: 160; from: 36; to: 144; value: 60 }
            GlassSlider { width: 160; value: 0.8 }
        }
    }
    GallerySection {
        title: "GlassProgressBar"
        note: qsTr("Barra de 8 px. Valor negativo = indeterminado (vai e volta). Com animações reduzidas, a barra indeterminada fica parada.")
        Column {
            spacing: 14
            GlassProgressBar { width: 340; value: 0.25 }
            GlassProgressBar { width: 340; value: 0.7 }
            GlassProgressBar { width: 340; value: -1 }
        }
    }
    GallerySection {
        title: "ProgressCard"
        note: qsTr("Cartão flutuante de operações longas (copiar, mover, lixeira).")
        Row {
            spacing: 16
            ProgressCard { shown: true; text: qsTr("Copiando 3 itens para Documentos…"); value: 0.4 }
            ProgressCard { shown: true; text: qsTr("Calculando…"); value: -1 }
        }
    }
}
