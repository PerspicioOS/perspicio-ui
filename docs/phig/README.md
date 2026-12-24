# Perspicio Human Interface Guidelines (PHIG)

**Versão 0.1.3 · acompanha o Perspicio UI 0.1.3**

Este documento é a referência permanente de como os aplicativos e a interface do Perspicio OS
devem parecer e se comportar. Vale para pessoas e para inteligências artificiais que
desenvolvem para o sistema. Se algo aqui contradiz o código do Perspicio UI, o código aprovado
vence e este documento deve ser corrigido.

Origem dos padrões: o **Fine** (referência visual original) e o **Iris** (a mesma identidade
em outro tipo de app). O **Perspicio UI** é a implementação centralizada dessa identidade.

---

## 1. Filosofia visual

O Perspicio é para quem vem do Windows e só quer ligar e usar. A interface deve ser
**calma, clara e previsível**.

- **Vidro, não enfeite.** A transparência e o desfoque dão profundidade e contexto (você
  percebe o que está atrás), mas nunca a ponto de atrapalhar a leitura. Na dúvida, mais firme.
- **Minimalismo funcional.** Cada elemento na tela tem uma função. Nada de bordas, sombras
  ou cores só para decorar. Minimalismo nunca justifica esconder uma função necessária.
- **Integrado.** A barra de título é a barra de ferramentas; a barra lateral chega até o topo.
  Os controles de janela são parte do app, não uma moldura estranha em volta dele.
- **Suave.** Cantos arredondados, cores suaves, animações curtas que explicam o que mudou.
- **Consistente.** Um botão do Fine e um botão do Iris são o mesmo botão. Quem aprende um
  app aprende todos.
- **Identidade própria.** Referências de outros sistemas são bem-vindas; cópia não.

## 2. Princípios de experiência

1. **Sem exigir conhecimento técnico.** Linguagem do dia a dia ("Mover para a lixeira", não
   "unlink"). Nunca mostrar caminhos, códigos de erro ou termos técnicos sem necessidade.
2. **Menos etapas.** A ação mais comum está a um clique; perguntas só quando a ação não pode
   ser desfeita.
3. **Feedback sempre.** Toda ação visível responde: hover, pressionado, progresso, aviso.
4. **Perdoar erros.** Preferir lixeira a apagar; desfazer a confirmar; confirmação só para o
   que não tem volta.
5. **Respeitar o usuário.** Tema, cor de destaque, animações e escala da tela vêm do sistema.
   Sem anúncios, rastreamento, telemetria ou conexões de rede desnecessárias.
6. **Funcionar sem internet.** Sempre.

## 3. Padrões de interação

| Situação | Padrão |
|---|---|
| Ação principal da janelinha | `PillButton { primary: true }` à direita |
| Ação que apaga para sempre | `ConfirmDialog` com `danger: true` (vermelho) |
| Confirmação comum | `ConfirmDialog { danger: false }` |
| Cancelar | sempre à esquerda da ação principal; Esc também cancela |
| Pedir um nome | `TextInputDialog` (seleciona o nome sem a extensão) |
| Abrir, salvar ou escolher pasta | `PFileDialog`; nunca o seletor do Qt ou do KDE, para manter a identidade |
| Operação longa | `ProgressCard` com "Cancelar" |
| Erro ou aviso que não exige decisão | `Toast` (some em 4,5 s); nunca uma janelinha |
| Opções secundárias | botão `⋯` na barra abrindo um `GlassMenu` |
| Clique direito | `GlassMenu` de contexto com as mesmas ações dos atalhos |
| Lugar sem conteúdo | `EmptyState` dizendo o que fazer |
| Mover a janela | arrastar a barra de título ou o cabeçalho da barra lateral |
| Maximizar | clique duplo na barra de título ou botão verde |

**Atalhos já usados no Fine e no Iris** (mantenha os mesmos em apps novos): Esc fecha o que
está aberto por cima, Ctrl + / Ctrl − / Ctrl 0 para zoom, Ctrl+F busca, Alt+← / Alt+→ para
voltar e avançar, F2 renomeia, Delete manda para a lixeira, Ctrl+C / Ctrl+X / Ctrl+V / Ctrl+A,
F11 tela cheia, Ctrl+O abre, Ctrl+W fecha a janela, Ctrl+Q fecha o app. Hoje o F5 atualiza no
Fine e inicia a apresentação no Iris; Ctrl+W e Ctrl+Q ainda não existem no Fine.
*Proposta:* padronizar esses dois pontos na migração.

## 4. Cores

Todas as cores vêm do `Theme`. Claro ou escuro segue o KDE automaticamente.

| Token | Escuro | Claro | Uso |
|---|---|---|---|
| `windowBg` | rgba(0.09, 0.10, 0.12, 74%/95%) | rgba(0.97, 0.97, 0.98, 74%/95%) | fundo da janela (com/sem desfoque) |
| `sidebarBg` | branco 5% | preto 3,5% | barra lateral |
| `menuBg` | rgba(0.13, 0.14, 0.17, 98%) | rgba(0.99, 0.99, 1.00, 98%) | menus, diálogos, painéis flutuantes |
| `fieldBg` | branco 7% | preto 5% | campos e botões comuns |
| `hover` | branco 8% | preto 6% | mouse por cima |
| `selected` | destaque 38% | destaque 22% | item atual, botão pressionado |
| `border` | branco 12% | preto 10% | bordas e separadores |
| `scrim` | preto 30% | preto 30% | atrás das janelinhas |
| `accent` | cor de destaque do KDE | ← | ação principal, foco, progresso |
| `danger` | #E5484D | #E5484D | apagar, erro |
| `text` | #F2F3F5 | #1C1D21 | texto |
| `subtext` | #A3A7B0 | #6B6F78 | texto secundário |
| `windowMinimize` / `Maximize` / `Close` | #FEBC2E / #28C840 / #FF5F57 | ← | botões de janela |
| `immersiveBg` | #0B0C0E | #0B0C0E | tela cheia (fotos, vídeos) |

Regras: a cor de destaque é do usuário, não do app; nunca a substitua por uma cor fixa.
Vermelho só para o que destrói. **Propostas** (aguardam aprovação): cor de alerta = âmbar
#FEBC2E; cor de sucesso ainda não definida.

## 5. Tipografia

Fonte do sistema, sem família própria. Tamanhos em pixels lógicos.

| Token | Tamanho | Uso |
|---|---|---|
| `fontHeader` | 20, DemiBold | nome do app na barra lateral |
| `fontTitle` | 17, DemiBold | título da janela, diálogo, painel |
| `fontLarge` | 15 | mensagem de estado vazio só com texto |
| `fontBody` | 14 | texto normal, menus, botões |
| `fontSmall` | 13 | pesquisa, avisos, informação secundária |
| `fontCaption` | 12 | legendas, títulos de grupo (DemiBold) |

Escreva como fala: frases curtas, sem ponto final em botões, reticências (…) quando a ação
abre uma janelinha ("Renomear…").

## 6. Iconografia

- **Ícones de arquivos e lugares:** tema do sistema (Breeze), 22 px na barra lateral.
- **Pastas:** a pasta azul própria do Fine (aba + painel de trás + frente com degradê
  `folderTop` → `folderBottom`).
- **Ícones de barra:** por enquanto, caracteres Unicode a 20 px (‹ › ↑ ▦ ☰ ⓘ ⋯ ↺ ↻ ⤢ − +).
  Simples e leves, mas dependem da fonte instalada. Um conjunto de ícones próprio
  (SVG, traço uniforme) é candidato para uma versão futura.
- **Ícone de app:** forma simples, reconhecível em 48 px, cores do sistema.

## 7. Espaçamentos e dimensões

Base: múltiplos de 2, com 6, 8, 10, 14 e 18 como valores mais comuns.

| Medida | Valor |
|---|---|
| Barra de título / ferramentas | 56 de altura; margens 14 (com botões) ou 18 (com texto) e 16 |
| Espaço entre itens da barra | 6; antes dos botões de janela, +10 |
| Barra lateral | 220 de largura; itens de 38; margem 10; espaço 2 |
| Botão de barra | 34 × 34 |
| Botão pílula | 36 de altura, 18 de cada lado do texto |
| Campo de texto / pesquisa | 42 / 34 de altura |
| Menu | 230 de largura, itens de 36, padding 6 |
| Janelinhas | largura 340–400, padding 22 (Sobre: 24), espaço 12–14 entre blocos |
| Botões de janela | Ø 14, espaço 8 |
| Bordas de redimensionar | 6 |

## 8. Arredondamentos

| Elemento | Raio |
|---|---|
| Janela | 18 (0 maximizada ou em tela cheia) |
| Diálogos, painéis flutuantes, cartões | 20 |
| Pesquisa | 17 (metade da altura) |
| Menus, campos de texto | 14 |
| Itens, botões de barra | 10 |
| Itens de menu | 9 |
| Botões pílula, avisos, barras flutuantes | metade da altura |

Elementos encostados na borda da janela usam o raio da janela menos 1 (17).

## 9. Transparência

- Fundo da janela: **74%** com desfoque do KWin, **95%** sem desfoque ou com transparência
  reduzida. Nunca menos de 74%.
- Superfícies por cima (menus, diálogos, painéis): **98%**, quase opacas, para leitura
  perfeita.
- O desfoque depende do compositor: veja [COMPOSITOR.md](../COMPOSITOR.md).

## 10. Animações

Curtas, funcionais, nunca bloqueiam o usuário.

| Token | Duração | Uso |
|---|---|---|
| `durationPress` | 80 ms | botão pressionado, alça |
| `durationProgress` | 100 ms | barra de progresso |
| `durationFade` | 150 ms | avisos e cartões aparecendo |
| `durationPanel` | 160 ms, OutCubic | painel lateral entrando |
| `durationNav` | 180 ms | controles que somem sozinhos |

Com "Velocidade das animações: Instantânea" no KDE, ou `Theme.reduceMotion`, todas viram 0
e a barra indeterminada para. Use sempre os tokens, nunca números soltos.

## 11. Acessibilidade

- **Teclado:** todo controle acionável recebe foco com Tab e aciona com Espaço ou Enter.
  O foco aparece como um contorno de 2 px na cor de destaque (só pelo teclado, nunca com o
  mouse; *aguarda aprovação visual*).
- **Leitores de tela:** botões de ícone devem ter `accessibleName` descrevendo a ação
  ("Voltar", não "‹").
- **Contraste:** texto principal sobre o vidro sempre com fundo de pelo menos 74%;
  texto secundário só para informação complementar.
- **Escala:** tudo em pixels lógicos; funciona com escala de 100% a 200%.
- **Preferências:** animações e transparência reduzidas respeitadas automaticamente.
- **Atalhos:** toda ação importante tem atalho e aparece também em menu.

## 12. Uso correto dos componentes

- Use o componente da biblioteca. Se ele não serve, **proponha uma mudança na biblioteca**
  em vez de criar uma cópia no app.
- Um componente novo e reutilizável entra no Perspicio UI depois de aprovado visualmente na
  Gallery.
- Não sobrescreva cores, raios ou tamanhos de um componente da biblioteca dentro do app.
- Componentes específicos de um app (a grade de arquivos do Fine, o visualizador do Iris)
  ficam no app, mas usam o `Theme`.

## 13. Exemplo de integração

```qml
import QtQuick
import QtQuick.Layouts
import Perspicio.UI

GlassWindow {
    id: win
    visible: true
    width: 900; height: 600
    title: "Meu app"

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Sidebar {
            title: "Meu app"
            cornerRadius: win.innerCornerRadius
            Layout.preferredWidth: Theme.sidebarWidth
            Layout.fillHeight: true
            SidebarItem { text: "Início"; current: true }
        }
        ColumnLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0
            TitleBar {
                Text { Layout.fillWidth: true; text: "Início"; color: Theme.text
                       font.pixelSize: Theme.fontTitle; font.weight: Font.DemiBold }
            }
            EmptyState { Layout.fillWidth: true; Layout.fillHeight: true; message: "Nada aqui ainda" }
        }
    }
}
```

App completo: [examples/ola-perspicio](../../examples/ola-perspicio).
`main.cpp`: `QQuickStyle::setStyle("Basic")`. `debian/control`:
`qml6-module-perspicio-ui (>= 0.1.0), qml6-module-perspicio-ui (<< 0.2~)`.

## 14. A interface do próprio sistema

O Perspicio UI é a referência visual também para área de trabalho, painéis, menu de
aplicativos, notificações, configurações, login, bloqueio e instalador. Mas cada parte tem
sua arquitetura, e nem toda parte do KDE Plasma pode simplesmente fazer `import Perspicio.UI`:

| Parte | Como o KDE monta | Caminho proposto |
|---|---|---|
| Apps nativos, instalador, ferramentas administrativas | QML próprio | usar o módulo diretamente |
| Tela de login (SDDM) | tema QML do SDDM | tema SDDM próprio que importa o módulo (ele está instalado no sistema) |
| Bloqueio de tela, splash | pacote de visual (look-and-feel) do Plasma | pacote look-and-feel próprio, reaproveitando o `Theme` |
| Painéis, menu de apps, notificações | Plasma Shell com temas SVG (Plasma Style) | **tema Plasma Style gerado a partir dos tokens** (cores, raios, transparência), sem importar o módulo |
| Decoração de janelas de apps de terceiros | tema de decoração do KWin (Aurorae) | tema Aurorae com os botões redondos nas cores do Perspicio |
| Cores dos apps KDE/Qt de terceiros | esquema de cores do KDE | esquema `.colors` gerado a partir do `Theme` |

Esses adaptadores são trabalho futuro e cada um será proposto antes de ser feito. O objetivo
é uma identidade só, mesmo onde a tecnologia é diferente.

## 15. Desempenho e energia

O Perspicio precisa rodar bem em computadores modestos e gastar pouca bateria.

- **Em repouso, nada se mexe.** Nenhuma animação contínua, nenhum timer repetitivo sem
  necessidade. Animações longas (progresso indeterminado, carregamento) só rodam enquanto
  aparecem: ligue `running` à visibilidade (`GlassProgressBar` já faz isso sozinha).
- **Crie sob demanda.** Telas, abas e janelinhas que não aparecem sempre ficam dentro de
  `Loader` e são criadas na primeira vez que o usuário pede. Os diálogos prontos da biblioteca
  já fazem isso.
- **Nada de efeitos caros.** Evite `layer.enabled`, `clip` em cada item de uma lista ou menu
  (se precisar recortar, recorte o contêiner), sombras
  desenhadas e `ShaderEffect`. O desfoque é do KWin; a profundidade vem da transparência e das
  bordas finas.
- **Imagens no tamanho certo.** Sempre `sourceSize` do tamanho exibido; carregue só quando a
  imagem aparece.
- **Use os componentes da biblioteca** em vez de cópias: uma otimização feita na biblioteca
  vale para todos os apps de uma vez.
- **Hardware limitado:** sem desfoque, o fundo já fica a 95% (o caminho mais leve).
  `Theme.reduceMotion` e `Theme.reduceTransparency` desligam o resto.

---

## Histórico

| Versão | Mudanças |
|---|---|
| 0.1 | Primeira versão, a partir do Fine 0.1.3 e do Iris 0.1.0 |
| 0.1.1 | Seção 15, Desempenho e energia |
| 0.1.3 | Padrão de seletor de arquivos (`PFileDialog`) |
