# Perspicio UI 0.1.3 — Referência dos componentes

Esta é a **interface pública** da biblioteca. Mudanças incompatíveis no que está aqui só
acontecem em nova versão "do meio" (0.x), com aviso e caminho de migração.

Todos os componentes vêm com `import Perspicio.UI`. Membros que começam com `_`
(`_focusRing`, `_built`, `_field`, `_onScreen`) são internos: não use nos apps. Origem: **F** = Fine 0.1.3,
**I** = Iris 0.1.0, **novo** = criado na biblioteca.

---

## Theme (singleton) · F/I

Fonte única de todos os valores visuais. Nunca escreva cores ou medidas soltas num app.

**Controle**

| Propriedade | Tipo | Padrão | Descrição |
|---|---|---|---|
| `scheme` | string | `"system"` | `"system"` segue o KDE; `"light"`/`"dark"` forçam |
| `dark` | bool (leitura) | — | tema escuro ativo |
| `blur` | bool | `false` | ligado pela `GlassWindow` quando o KWin desfoca |
| `reduceMotion` | bool | igual ao KDE | zera as durações de animação |
| `reduceTransparency` | bool | `false` | fundo da janela sempre a 95% |
| `pal` | SystemPalette | — | paleta do sistema |
| `system` | SystemPreferences | — | preferências lidas do KDE |

**Cores**: `windowBg`, `sidebarBg`, `hover`, `selected`, `border`, `fieldBg`, `menuBg`,
`scrim`, `accent`, `accentText`, `danger`, `text`, `subtext`, `immersiveBg`, `textOnDark`,
`subtextOnDark`, `windowMinimize`, `windowMaximize`, `windowClose`, `folderBack`,
`folderTop`, `folderBottom`, `glassOpacity`. Valores: [PHIG › Cores](phig/README.md#4-cores).

**Opacidades**: `opacityDisabled` 0,4 · `opacityDisabledButton` 0,35 · `opacityControlIdle` 0,85.

**Raios**: `radius` 18 · `itemRadius` 10 · `dialogRadius` 20 · `menuRadius` 14 ·
`menuItemRadius` 9 · `fieldRadius` 14 · `searchRadius` 17.

**Medidas**: `toolbarHeight` 56 · `toolbarSpacing` 6 · `sidebarWidth` 220 ·
`sidebarItemHeight` 38 · `sidebarSectionHeight` 34 · `toolbarButtonSize` 34 ·
`buttonHeight` 36 · `buttonPadding` 18 · `fieldHeight` 42 · `searchHeight` 34 ·
`searchWidth` 180 · `iconSize` 22 · `menuWidth` 230 · `menuItemHeight` 36 · `menuPadding` 6 ·
`dialogPadding` 22 · `resizeMargin` 6 · `windowControlSize` 14 · `windowControlSpacing` 8 ·
`toastHeight` 46 · `focusRingWidth` 2.

**Tipografia**: `fontCaption` 12 · `fontSmall` 13 · `fontBody` 14 · `fontLarge` 15 ·
`fontTitle` 17 · `fontHeader` 20 · `fontGlyph` 20 · `fontMenuArrow` 18.

**Animações** (viram 0 com `reduceMotion`): `durationPress` 80 · `durationProgress` 100 ·
`durationFade` 150 · `durationPanel` 160 · `durationNav` 180. Fixos: `durationIndeterminate`
700 · `toastTimeout` 4500.

---

## Janelas

### GlassWindow · F/I
`ApplicationWindow` sem moldura do sistema, com fundo de vidro, desfoque do KWin, borda fina,
cantos de 18 (retos quando maximizada ou em tela cheia) e bordas de redimensionamento.
O conteúdo fica **a 1 px da borda** (atenção às coordenadas de `menu.popup(x, y)`).

| Propriedade | Tipo | Padrão | |
|---|---|---|---|
| `maximized`, `fullScreen`, `squareCorners` | bool (leitura) | | estado da janela |
| `cornerRadius` | int (leitura) | 18 ou 0 | raio atual da janela |
| `innerCornerRadius` | int (leitura) | 17 ou 0 | para conteúdo encostado na borda (barra lateral) |
| `blurAvailable` | bool (leitura) | | o KWin está desfocando |
| `frameColor` | color | `Theme.windowBg` | Iris em tela cheia: `Theme.immersiveBg` |
| `frameBorder` | bool | `true` | borda fina |
| `resizable` | bool | `true` | bordas de redimensionamento |

Função: `toggleMaximize()`.

### TitleBar · F/I
Barra superior de 56 px: arrasta a janela, clique duplo maximiza, termina com `WindowControls`.
Os filhos entram numa `RowLayout` com espaçamento 6 (use `Layout.fillWidth` no título).

| Propriedade | Padrão | |
|---|---|---|
| `leftMargin` | 14 | Fine 14 (começa com botões), Iris 18 (começa com texto) |
| `rightMargin` | 16 | |
| `showWindowControls` | `true` | |

### WindowControls · F/I
Minimizar, maximizar/restaurar e fechar; age na janela em que está.
Propriedades: `canMinimize`, `canMaximize` (padrão `true`).

### WindowControlButton · F/I
Um botão redondo de 14 px. Propriedades: `dotColor`, `accessibleName`. Sinal: `clicked()`.

### ResizeHandles · F/I
Bordas invisíveis de 6 px. Propriedade: `win` (a janela). Já incluído na `GlassWindow`.

### WindowBlur (C++) · F/I
Desfoque atrás da janela via KWin. Propriedades: `window`, `radius`, `available` (leitura).
Já incluído na `GlassWindow`. Veja [COMPOSITOR.md](COMPOSITOR.md).

---

## Controles

### PillButton · F/I
Botão em pílula, altura 36. Propriedades: `text`, `primary`, `danger`. Sinal: `clicked()`.
Teclado: Tab, Espaço, Enter (**novo**).

### ToolbarButton · F/I
Botão 34 × 34 com ícone de texto. Propriedades: `glyph`, `accessibleName` (**novo**,
padrão = glyph; descreva a ação, ex. "Voltar"). Sinal: `clicked()`.

### GlassTextField · F
`TextField` de 42 px, raio 14, borda de destaque com foco. Herda toda a API do `TextField`.

### SearchField · F
`TextField` de 180 × 34, raio 17, texto 13.

### GlassSlider · F
`Slider` fino (trilho de 4 px, alça de 16). Herda a API do `Slider`.

### GlassProgressBar · F
Barra de 8 px. `value` (0 a 1; negativo = indeterminado), `running`, `indeterminate` (leitura).
Desde a 0.1.1 a animação para sozinha quando a barra ou a janela não está visível.

### ProgressCard · F
Cartão flutuante 380 × 62 com texto, "Cancelar" e barra. Propriedades: `shown`, `text`,
`value`, `cancelable`, `cancelText`. Sinal: `canceled()`.

### Toast · F/I
Aviso em pílula de 46 px. `show(mensagem)`, `hide()`, `text`, `shown`, `timeout` (4500),
`maxWidth` (padrão `parent.width - 60`; Fine usa `parent.width - 300`). Posicione com anchors.

### FocusRing · novo (aguarda aprovação visual)
Contorno de 2 px na cor de destaque, 3 px fora do controle. `shown`, `radius`.

---

## Menus

### GlassMenu · F/I
`Menu` com largura 230, raio 14, padding 6, delegate `GlassMenuItem`. Para submenu, coloque
um `GlassMenu` com `title` dentro de outro.

### GlassMenuItem · F/I
Item de 36 px, raio 9; desabilitado a 40%; invisível não ocupa espaço; seta `›` nos submenus.
Desde a 0.1.1, `indicator` é `null` (itens marcáveis não fazem parte do padrão visual).

### GlassMenuSeparator · F/I
Linha de 1 px na cor de borda.

---

## Caixas de diálogo

### GlassDialog · F/I
Base (`Popup`): centralizada, modal, fundo escurecido a 30%, raio 20, padding 22, largura 400,
Esc ou clique fora fecha. Monte o conteúdo em `contentItem`. Nos diálogos prontos
(`ConfirmDialog`, `TextInputDialog`, `AboutDialog`), o conteúdo é criado na primeira abertura
(0.1.1); use sempre as propriedades públicas, nunca os filhos de `contentItem`.

### ConfirmDialog · F/I
| Membro | |
|---|---|
| `title`, `message`, `confirmText`, `cancelText` | textos |
| `danger` | `true` (padrão, botão vermelho) ou `false` (cor de destaque) |
| `openWith(título, mensagem, textoDoBotão)` | abre |
| `confirmed()`, `canceled()` | sinais (`canceled` só pelo botão Cancelar) |

O Fine guardava `mode` e `paths` no próprio diálogo. Na biblioteca isso fica com o app:
declare `ConfirmDialog { property string mode; property var paths: [] }`.

### TextInputDialog · F (NameDialog)
| Membro | |
|---|---|
| `title`, `okText`, `cancelText`, `placeholderText` | |
| `text` | texto do campo (string; acompanha a digitação) |
| `selectAll` | `false`: seleciona o nome sem a extensão; `true`: tudo (pastas) |
| `openWith(título, textoInicial, textoDoBotão, selecionarTudo)` | igual ao `NameDialog.openWith` do Fine |
| `submit()` | envia (ignora texto vazio; remove espaços das pontas) |
| `submitted(value)` | sinal |

### AboutDialog · I
`appName`, `version`, `iconSource`, `description`, `details`, `closeText`. Largura 340,
padding 24, ícone de 72.

### PFileDialog · 0.1.3
Seletor de arquivos: abrir um ou vários arquivos, salvar e escolher pasta. Visual do seletor
da PStore 0.1.4: locais à esquerda (pasta pessoal, Downloads, sistema de arquivos e
dispositivos externos), lista arredondada com ícones de traço, filtros em pílulas e botões em
pílula. Só escolhe caminhos: não abre, não grava e não executa nada.

```qml
PFileDialog {
    id: openDialog
    title: qsTr("Abrir imagem")
    nameFilters: [qsTr("Imagens (*.png *.jpg *.webp)"), qsTr("Todos os arquivos (*)")]
    onAccepted: viewer.load(selectedFile)
}
// openDialog.open()

PFileDialog {
    id: saveDialog
    mode: PFileDialog.Save
    fileName: qsTr("Sem título")
    defaultSuffix: "txt"
    onAccepted: editor.saveTo(selectedFile)
}
```

| Membro | Padrão | |
|---|---|---|
| `mode` | `PFileDialog.Open` | `Open`, `Save` ou `SelectFolder` |
| `title` | | título da janelinha |
| `acceptText` | conforme o modo | "Abrir", "Salvar" ou "Escolher pasta" |
| `multiple` | `false` | vários arquivos (só em `Open`): Ctrl+clique, Shift+clique, Ctrl+A |
| `nameFilters` | `[]` | `"Rótulo (*.ext1 *.ext2)"`; até 4 aparecem em pílulas, mais do que isso num menu; sem diferenciar maiúsculas |
| `currentFilter` | `0` | índice do filtro escolhido |
| `folder` | pasta pessoal | pasta mostrada; segue a navegação (leia depois para saber a última pasta) |
| `fileName` | | nome sugerido em `Save` (o nome vem selecionado sem a extensão) |
| `defaultSuffix` | | extensão acrescentada em `Save` quando o nome não tem; sem ela, a do primeiro filtro `*.ext` |
| `confirmOverwrite` | `true` | em `Save`, pergunta antes de substituir um arquivo que já existe |
| `showHidden` | `false` | arquivos e pastas ocultos (Ctrl+H) |
| `selectedFile` (leitura) | | caminho escolhido (o primeiro, se forem vários) |
| `selectedFiles` (leitura) | | todos os caminhos escolhidos |
| `open()` | | abre em `folder` (vazio: pasta pessoal) |
| `openAt(pasta)` | | abre na pasta indicada na primeira vez e, depois, na última pasta usada |
| `accepted()`, `rejected()` | | sinais (`rejected` ao cancelar, Esc ou clique fora) |

Enquanto uma pasta é lida, a lista fica vazia e nada pode ser confirmado (botão, Enter,
duplo clique), nem marcado; voltar de pasta e cancelar continuam funcionando (0.1.4).
A pergunta de sobrescrita considera todos os arquivos da pasta atual, mesmo os escondidos
pelo filtro ou ocultos, e vale só para a leitura em que foi feita: navegar, recarregar ou fechar
o seletor a cancela. Ao salvar, o seletor confere no disco, fora da linha da interface, se o nome
já existe ou é uma pasta; durante essa consulta nada pode ser confirmado.

Em `SelectFolder`, só pastas aparecem; o botão escolhe a pasta marcada na lista ou, sem
nenhuma marcada, a pasta atual. Em `Save`, digitar o nome de uma pasta existente entra nela.

**Teclado:** setas, Page Up/Down, Home/End, Enter (entra na pasta ou confirma), Backspace ou
Alt+↑ (pasta acima), Ctrl+H (ocultos), Ctrl+A (todos, em seleção múltipla), Ctrl+Espaço
(marca ou desmarca, em seleção múltipla), digitar o começo de um nome para achar, Tab entre
locais, lista, nome e botões, Esc cancela.

**Desempenho:** a leitura de pastas e da lista de dispositivos é feita fora da linha da
interface, numa fila própria de no máximo duas linhas de execução que terminam sozinhas
depois de 10 s paradas: nenhum processo fica em segundo plano. Se o usuário muda de pasta no
meio de uma leitura lenta, a anterior para e é descartada. Filtros e ocultos são aplicados em
memória, sem ler o disco de novo. A lista só cria as linhas visíveis. O conteúdo da janelinha
é criado na primeira abertura. Medido: 20.000 arquivos lidos em ~150 ms, com a maior pausa da
interface em ~11 ms (veja docs/TESTS.md).

Os dispositivos são lidos de novo a cada abertura (sem monitoramento permanente).
`PFileDialogModel` e as peças `FileDialog*` são internos: use só o `PFileDialog`.

### Ícones (provedor `perspicio-icon`) · 0.1.3
O plugin registra em todo app o provedor `image://perspicio-icon/<nome>/<RRGGBB>` com os ícones
de traço do seletor (mesmo desenho da PStore): `home`, `download`, `computer`, `drive`,
`folder`, `document`, `image`, `appimage`, `up`, `check`. Por enquanto é de uso interno; um
componente público de ícones depende da sua aprovação (veja docs/REVIEW-0.1.1.md).

---

## Estrutura

### Sidebar · F
Barra lateral (220 px), fundo `sidebarBg`, cantos esquerdos, cabeçalho de 56 px com `title`
(também arrasta a janela). Filhos entram numa coluna com margem 10 e espaçamento 2.
Propriedades: `title`, `cornerRadius` (use `GlassWindow.innerCornerRadius`).

### SidebarItem · F
Item de 38 px com ícone de 22 e texto 14. Teclado: Tab, Espaço e Enter.

| Membro | |
|---|---|
| `text`, `iconSource`, `current` | |
| `acceptDrops` | recebe itens soltos; mostra a borda de 2 px enquanto algo é arrastado por cima |
| `dragOver` (leitura) | algo está sendo arrastado por cima |
| `dropHighlight` | força a borda de "soltar aqui" |
| `rightMargin` | 10; o Fine usa 6 quando há botão de ejetar |
| filhos | ficam à direita do texto (ex.: botão de ejetar) |
| `clicked()`, `dropped(drop)` | sinais (`drop.urls`, `drop.hasUrls`; já aceito) |

### SidebarSection · F
Título de grupo (34 px, texto 12 negrito). Propriedade: `text`.

### GlassPanel · F/I
Superfície flutuante: `menuBg`, borda fina, raio 20 (pílula: `radius: height / 2`).

### Separator · I
Linha de 1 px. `vertical: true` → 1 × 22.

### EmptyState · F/I
| Propriedade | |
|---|---|
| `iconSource`, `title`, `message`, `actionText` | completo (modelo do Iris) |
| só `message` | só texto, 15 px, cor secundária (modelo do Fine) |
| `error` | ícone a 45% e sem botão |
| `onDark` | texto claro fixo, para tela cheia |
| `compact` (leitura) | verdadeiro no modo só texto |
| `actionTriggered()` | sinal do botão |

---

## SystemPreferences (C++) · novo
Lido pelo `Theme`. `reduceMotion` (leitura): verdadeiro quando o KDE está com a velocidade das
animações em "Instantânea" (`AnimationDurationFactor=0` em `~/.config/kdeglobals`).
O arquivo é observado; a mudança vale na hora.
