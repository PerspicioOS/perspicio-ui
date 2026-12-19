# Migração do Fine e do Iris para o Perspicio UI

**Status: planejado, não iniciado.** A migração só começa com autorização, depois dos testes na
Gallery, e em trabalho separado para cada app (um ramo Git por app, preservando o histórico).

## De → para

| Fine / Iris | Perspicio UI | Observação |
|---|---|---|
| `Theme.qml` | `Theme` | mesmos nomes; apagar a cópia local |
| `WindowBlur` (C++) | já dentro da `GlassWindow` | apagar `windowblur.*` e o bloco KF6 do CMake |
| `ApplicationWindow` + `Rectangle frame` + `ResizeHandles` + `WindowBlur` | `GlassWindow` | Iris: `frameColor: fullScreen ? Theme.immersiveBg : Theme.windowBg`, `frameBorder: !fullScreen` |
| `component WinDot` + `Row` com 3 | `WindowControls` | |
| barra de 56 px com `DragHandler` | `TitleBar` | Iris: `leftMargin: 18`; tela cheia: `visible: !fullScreen` |
| `PillButton`, `ToolbarButton` | iguais | ganham teclado; informar `accessibleName` nos glyphs |
| `FineMenu`, `FineMenuItem`, `FineMenuSeparator` | `GlassMenu`, `GlassMenuItem`, `GlassMenuSeparator` | submenus inline do Fine viram `GlassMenu` |
| `FineSlider` | `GlassSlider` | |
| campo de busca inline | `SearchField` | |
| `ConfirmDialog` | `ConfirmDialog` | Fine: declarar `property string mode` e `property var paths` na instância |
| `NameDialog` | `TextInputDialog` | `openWith` igual; `mode`/`target` passam a ser propriedades da instância |
| `AboutDialog` (Iris) | `AboutDialog` | passar `appName`, `iconSource`, `description`, `details` |
| `EmptyState` (Iris) | `EmptyState` | `iconSource` e `actionText` explícitos |
| texto "pasta vazia" (Fine) | `EmptyState { message: … }` | modo só texto |
| cartão de progresso inline (Fine) | `ProgressCard` | |
| aviso inline | `Toast` | Fine: `maxWidth: parent.width - 300` |
| `Sidebar` (Fine) | `Sidebar` + `SidebarItem` + `SidebarSection` | modelos de locais e dispositivos continuam no Fine |

## Pontos de atenção

1. **Coordenadas de menus**: o conteúdo da `GlassWindow` começa a 1 px da borda. `popup()`
   sem coordenadas (no mouse) ou relativo a um botão não muda; `popup(x, y)` absoluto desloca
   1 px.
2. **Enter nos botões**: o Fine tem um atalho global de Enter para abrir o item selecionado.
   Um `Shortcut` vence o teclado do botão focado; o Espaço continua funcionando. Avaliar ao
   migrar.
3. **Dependências**: `debian/control` dos apps ganha
   `qml6-module-perspicio-ui (>= 0.1.0), qml6-module-perspicio-ui (<< 0.2~)` e perde
   `libkf6windowsystem-dev` no Build-Depends.
4. **Configurações do usuário**: nenhuma muda (a biblioteca não grava nada).
5. **Verificação**: repetir a comparação pixel a pixel do app antes e depois
   ([TESTS.md](TESTS.md)) e usar o app por alguns dias.
