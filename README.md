# Perspicio UI

Biblioteca oficial de interfaces do **Perspicio OS**: o tema, a janela Liquid Glass e os
componentes visuais compartilhados por todos os aplicativos nativos.

> O Fine estabeleceu o padrão. O Iris demonstrou sua aplicação. O Perspicio UI o consolida.

- Versão: **0.1.5 (estável)**
- Módulo QML: **`Perspicio.UI`**
- Repositório: https://github.com/PerspicioOS/perspicio-ui
- Licença: **[MIT](LICENSE)**. Use, altere, redistribua e venda à vontade, inclusive em projetos
  com outra licença; só mantenha o aviso de créditos.

```qml
import QtQuick
import Perspicio.UI

GlassWindow {
    visible: true
    width: 900; height: 600
    TitleBar { Text { text: "Olá"; color: Theme.text; font.pixelSize: Theme.fontTitle } }
}
```

## O que tem na biblioteca

Todos os componentes foram extraídos do Fine 0.1.3 e do Iris 0.1.0. A aparência foi
conferida **pixel a pixel** contra o código original: 16 cenas, temas claro e escuro, zero
pixels diferentes (veja [docs/TESTS.md](docs/TESTS.md)).

| Grupo | Componentes |
|---|---|
| Tema | `Theme` (singleton): cores, opacidades, raios, medidas, tipografia, animações |
| Janelas | `GlassWindow`, `TitleBar`, `WindowControls`, `WindowControlButton`, `ResizeHandles`, `WindowBlur` |
| Controles | `PillButton`, `ToolbarButton`, `GlassTextField`, `SearchField`, `GlassSlider`, `GlassProgressBar`, `ProgressCard`, `Toast`, `FocusRing` |
| Menus | `GlassMenu`, `GlassMenuItem`, `GlassMenuSeparator` (submenu = `GlassMenu` dentro de outro) |
| Diálogos | `GlassDialog`, `ConfirmDialog`, `TextInputDialog`, `AboutDialog`, `PFileDialog` (0.1.3) |
| Estrutura | `Sidebar`, `SidebarItem`, `SidebarSection`, `GlassPanel`, `Separator`, `EmptyState` |

![Perspicio UI Gallery](docs/images/gallery-p0-claro.png)

**0.1.5:** atualização do desfoque sincronizada com o novo quadro (inclusive no Wayland
com renderizador software), região de superfície inteira quando maximizada e transparência
por janela. A candidata teste2 foi aprovada pelo usuário em seu computador; a versão estável preserva sua implementação.

**0.1.4:** correção de uma condição de corrida no `PFileDialog`: enquanto uma pasta é lida,
nada da pasta anterior pode ser confirmado.

**0.1.3:** novo `PFileDialog`, o seletor de arquivos compartilhado (abrir um ou vários
arquivos, salvar com confirmação de sobrescrita, escolher pasta), feito a partir do seletor da
PStore 0.1.4. A leitura das pastas não trava a janela, mesmo com pastas enormes ou pendrives
lentos. Veja [docs/COMPONENTS.md](docs/COMPONENTS.md#pfiledialog--013).

**0.1.1:** revisão de desempenho. Os apps abrem com 23% menos objetos de interface, menus
abertos usam 20% menos lotes de desenho na GPU e nada consome CPU escondido. A aparência e a
API não mudaram. Detalhes em [docs/PERFORMANCE.md](docs/PERFORMANCE.md) e
[docs/REVIEW-0.1.1.md](docs/REVIEW-0.1.1.md).

Referência completa: [docs/COMPONENTS.md](docs/COMPONENTS.md).
Diretrizes de design: [Perspicio Human Interface Guidelines (PHIG)](docs/phig/README.md).

**Novidades sem mudar a aparência com o mouse:** foco pelo teclado (Tab, Espaço, Enter) e nomes
para leitores de tela nos botões; animações reduzidas (segue o KDE automaticamente) e
transparência reduzida.

**Propostas aguardando aprovação** (só na Gallery, fora do módulo): caixa de seleção, botão de
alternância, dica de ferramenta e diálogos de informação, alerta e erro.

## Compilar e instalar

No Debian 13:

```sh
./build-deb.sh
sudo apt install ../qml6-module-perspicio-ui_*.deb ../perspicio-ui-gallery_*.deb
perspicio-ui-gallery
```

Pacotes gerados:

| Pacote | Conteúdo | Quem precisa |
|---|---|---|
| `qml6-module-perspicio-ui` | módulo QML em `/usr/lib/<multiarch>/qt6/qml/Perspicio/UI` | todo app que usa a biblioteca |
| `perspicio-ui-gallery` | a Gallery | só quem desenvolve (opcional; fora da instalação padrão e da ISO) |

Não existe pacote `-dev`: nenhum app liga com a biblioteca em C++, todos usam
`import Perspicio.UI`. O desfoque usa o KF6WindowSystem (já presente no KDE Plasma).

Para desenvolver sem instalar:

```sh
cmake -S . -B build -G Ninja
cmake --build build
QML_IMPORT_PATH=build/qml ./build/gallery/perspicio-ui-gallery
cd build && ctest --output-on-failure
```

Opções do CMake: `PERSPICIO_UI_BLUR` (`AUTO`/`ON`/`OFF`), `PERSPICIO_UI_BUILD_GALLERY`,
`PERSPICIO_UI_BUILD_TESTS`, `PERSPICIO_UI_QML_INSTALL_DIR`.

## Usar num aplicativo

1. No `debian/control` do app:
   ```
   Depends: ..., qml6-module-perspicio-ui (>= 0.1.0), qml6-module-perspicio-ui (<< 0.2~)
   ```
   Enquanto a versão começar com 0, cada versão "do meio" (0.1 → 0.2) pode trazer mudanças
   incompatíveis. Por isso o limite superior.
2. No QML: `import Perspicio.UI`.
3. No `main.cpp`: `QQuickStyle::setStyle("Basic")`, como o Fine e o Iris já fazem.
4. Não escreva cores, raios ou tamanhos soltos: use o `Theme`.

Exemplo completo: [examples/ola-perspicio](examples/ola-perspicio).

## Estrutura

```text
perspicio-ui/
├── src/                     C++ (só o que o QML não faz: desfoque, preferências do KDE)
├── qml/Perspicio/UI/        o módulo: theme/ controls/ windows/ menus/ dialogs/ layouts/
├── gallery/                 Perspicio UI Gallery
├── tests/                   testes C++ (QtTest) e QML (Qt Quick Test)
├── examples/ola-perspicio/  app de exemplo
├── docs/                    PHIG, referência dos componentes, compositor, migração, testes
├── debian/                  empacotamento
├── build-deb.sh
└── LICENSE
```

## Dependências

**Execução:** Qt 6.7 ou mais novo (Debian 13: 6.8): Core, Gui, Qml, Quick, QuickControls2.
Também os módulos QML qtquick, controls, layouts, templates, window e workerscript, o
plugin de imagens SVG do Qt (`qt6-svg-plugins`, para os ícones do `PFileDialog`) e o
KF6WindowSystem e KWayland (para o desfoque e o envio do estado Wayland, no pacote oficial).

**Compilação:** cmake ≥ 3.21, ninja, qt6-base-dev, qt6-declarative-dev,
qt6-declarative-dev-tools, libkf6windowsystem-dev e kwayland-dev.

## Versionamento

Versionamento semântico, independente dos apps. A interface pública é tudo o que está em
[docs/COMPONENTS.md](docs/COMPONENTS.md). Componentes que forem substituídos continuam
funcionando por pelo menos uma versão, com aviso na documentação e um caminho de migração.

## Privacidade e segurança

Nenhuma conexão de rede, nenhuma telemetria, nenhum privilégio administrativo. A única
leitura fora do app é o arquivo `~/.config/kdeglobals`, para respeitar a preferência de
animações do usuário.

## Limitações conhecidas

Veja [docs/TESTS.md](docs/TESTS.md#limitações-conhecidas).
