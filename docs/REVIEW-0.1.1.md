# Revisão geral do Perspicio UI (dezembro de 2026, versão 0.1.1)

Revisão feita sobre o código da biblioteca e sobre o uso dela nos 12 aplicativos nativos:
Fine, PImage, PText, PMedia, PPDF, PShot, PStore, PCalc, PZip, Pulse, PConfig e Vox.

## Uso da biblioteca nos apps

- 27 dos 30 tipos são usados. Não aparecem diretamente: `ResizeHandles`, `WindowControls`
  e `WindowBlur` (todos já vêm dentro da `GlassWindow` e da `TitleBar`).
- Mais usados: `PillButton` (146), `GlassMenuItem` (137), `GlassMenuSeparator` (73),
  `GlassMenu` (60), `ToolbarButton` (57).
- 58 tokens do `Theme` em uso; nenhum app usa algo fora da interface documentada.
- Nenhum app mexe no interior dos componentes (`contentItem`, filhos internos). Por isso as
  otimizações da 0.1.1 não afetam os apps.
- Só o PShot liga `Theme.blur` por conta própria (para a sobreposição de captura).

## Inconsistências encontradas (não corrigidas: mudariam a aparência ou a API)

1. **Componentes repetidos nos apps.** A chave liga/desliga proposta na Gallery foi copiada
   como `SettingSwitch`/`Switch` em **6 apps**, com o mesmo desenho (36 × 20, bolinha de 16).
   Também se repetem `SettingRow` (6 apps), `OptionSelector` (6), `IconButton` (4),
   `NumberStepper` (3) e `Glyph` (3). **Sugestão:** aprovar a chave proposta e levar esses
   componentes para a biblioteca numa 0.2.0, depois migrar os apps.
2. **`PillButton` desabilitado não muda de aparência.** Os apps compensam com `opacity`
   manual em 9 lugares (PZip, PPDF, PStore, PConfig e PText), e **com valores diferentes**:
   uns usam 0,35 (`opacityDisabledButton`), outros 0,4 (`opacityDisabled`). O mesmo botão
   desabilitado aparece diferente conforme o app. **Sugestão:** definir um estado desabilitado
   oficial no `PillButton` e remover os ajustes manuais na migração. Precisa da sua escolha
   entre 0,35 e 0,4.
3. **`SidebarItem` desabilitado** também não tem aparência própria.
4. **Duas opacidades de desabilitado** (0,4 nos itens de menu, 0,35 nos botões de barra),
   herdadas do Fine. Mantidas como estão.
5. **Ícones de barra em caracteres Unicode**: dependem da fonte instalada. Um conjunto de
   ícones próprio continua sendo o próximo passo recomendado.

## Pensando na Perspicio Shell

- O módulo já pode ser usado por qualquer processo QML (painéis, menus, notificações).
- **Ponto de atenção:** `Theme.blur` é um só por processo. Na shell, painel, menu e
  notificações são janelas diferentes do mesmo processo, e cada uma pode ou não estar
  desfocada. **Sugestão para a 0.2.0:** transparência por janela (uma propriedade anexada,
  como `GlassWindow.glass`), mantendo `Theme.windowBg` como está para os apps.
- A criação sob demanda introduzida na 0.1.1 (diálogos, contorno de foco, ícones) beneficia
  ainda mais a shell, que fica aberta o tempo todo.
- Para a shell, usar `Loader` em telas que não aparecem sempre (central de notificações,
  menu de aplicativos) e ligar `running` das animações à visibilidade, como faz a
  `GlassProgressBar`. As regras estão na PHIG, seção 15.
