import QtQuick
import Perspicio.UI

Page {
    id: page

    GallerySection {
        title: qsTr("Confirmação")
        note: qsTr("ConfirmDialog: danger (padrão) para ações sem volta; danger: false para confirmações comuns.")
        Row {
            spacing: 8
            PillButton {
                text: qsTr("Apagar itens…")
                onClicked: confirm.openWith(qsTr("Apagar 2 itens?"),
                    qsTr("Eles serão apagados para sempre. Esta ação não pode ser desfeita."), qsTr("Apagar"))
            }
            PillButton {
                text: qsTr("Confirmação comum…")
                onClicked: neutral.openWith(qsTr("Usar o Iris para abrir imagens?"),
                    qsTr("Você pode mudar isso depois nas Configurações do sistema."), qsTr("Usar o Iris"))
            }
        }
    }
    GallerySection {
        title: qsTr("Entrada de texto")
        note: qsTr("TextInputDialog: ao abrir, seleciona o nome sem a extensão (ou tudo, para pastas).")
        Row {
            spacing: 8
            PillButton { text: qsTr("Renomear arquivo…"); onClicked: input.openWith(qsTr("Renomear"), "relatório.pdf", qsTr("Renomear"), false) }
            PillButton { text: qsTr("Nova pasta…"); onClicked: input.openWith(qsTr("Nova pasta"), qsTr("Nova pasta"), qsTr("Criar"), true) }
        }
    }
    GallerySection {
        title: qsTr("Janela Sobre")
        note: qsTr("AboutDialog: ícone, nome, versão, descrição e uma linha sobre licença e privacidade.")
        PillButton { text: qsTr("Sobre o Perspicio UI Gallery…"); onClicked: about.open() }
    }
    GallerySection {
        title: qsTr("Informação, alerta e erro")
        proposal: true
        note: qsTr("Ainda não existem no Fine nem no Iris. A proposta está na página Propostas.")
        Caption { text: qsTr("Veja \"Propostas (0.1.0)\" na barra lateral.") }
    }
    GallerySection {
        title: qsTr("Resultado")
        Caption { id: result; text: qsTr("Nenhuma ação ainda.") }
    }

    ConfirmDialog { id: confirm; onConfirmed: result.text = qsTr("Confirmado: apagar"); onCanceled: result.text = qsTr("Cancelado") }
    ConfirmDialog { id: neutral; danger: false; onConfirmed: result.text = qsTr("Confirmado: usar o Iris") }
    TextInputDialog { id: input; onSubmitted: value => result.text = qsTr("Nome digitado: %1").arg(value) }
    AboutDialog {
        id: about
        appName: "Perspicio UI Gallery"
        version: galleryVersion
        iconSource: galleryIcon
        description: qsTr("Vitrine dos componentes do Perspicio UI")
        details: qsTr("Software livre · licença MIT\nSem anúncios, sem rastreamento, funciona sem internet.")
    }
}
