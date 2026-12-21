# Desempenho do Perspicio UI 0.1.1 comparado à 0.1.0

## Resumo

| Medida (app típico, mediana de 11 processos) | 0.1.0 | 0.1.1 | Diferença |
|---|---:|---:|---:|
| Objetos criados ao abrir | 527 | 406 | **−23%** |
| Tempo até carregar a interface | 63,3 ms | 56,8 ms | **−10%** |
| Tempo até o primeiro quadro | 69,5 ms | 62,0 ms | **−11%** |
| Memória adicional da interface | 31,6 MB | 30,6 MB | −3% (≈ −0,9 MB) |
| Lotes de desenho da GPU com o menu aberto | 50 | 40 | **−20%** |
| Lotes de desenho da GPU com a janela parada | 35 | 35 | igual |
| CPU em repouso | 0 ms | 0 ms | igual (já era zero) |
| CPU em repouso com barra indeterminada escondida (10 s) | 50–70 ms | **0 ms** | −100% |
| Reenvios do desfoque ao KWin ao minimizar e restaurar | 2 | **0** | −100% |
| Primeira abertura da janela "Sobre" | 6,2 ms | 7,1 ms | +0,9 ms (custo que saiu da abertura do app) |

Aparência: **idêntica**. Foram comparadas pixel a pixel 16 cenas contra o código original do
Fine e do Iris e 22 telas da Gallery contra a 0.1.0; as únicas diferenças são a posição da
barra indeterminada animada no instante da captura, a mesma variação que aparece entre duas
execuções da própria 0.1.0.

## O que mudou

1. **Diálogos sob demanda.** O conteúdo de `ConfirmDialog`, `TextInputDialog` e `AboutDialog`
   só é criado na primeira vez que a janelinha abre e depois é mantido. Um app com quatro
   diálogos economizava 133 objetos (e o ícone do "Sobre") a cada abertura. A primeira abertura
   de cada diálogo fica cerca de 1 ms mais lenta; as seguintes são iguais.
2. **Contorno de foco sob demanda.** `PillButton`, `ToolbarButton`, `SidebarItem` e
   `WindowControlButton` criam o contorno só quando recebem foco pela primeira vez. Quem usa só
   o mouse nunca o cria.
3. **Itens de menu mais leves e mais rápidos de desenhar.** Saiu o `clip` (cada item virava
   um lote de desenho separado na GPU) e o indicador de "marcado" herdado do estilo Basic, que
   era criado em todo item e nunca aparecia.
4. **Animação só na tela.** `GlassProgressBar` indeterminada para de animar quando a barra, a
   página ou a janela não está visível (ou está minimizada), mesmo com `running: true`. Antes,
   um app com uma operação em andamento numa aba escondida acordava o processador ~60 vezes
   por segundo sem desenhar nada.
5. **Desfoque sem trabalho repetido.** O `WindowBlur` só reenvia a região ao KWin quando o
   tamanho, o raio ou a janela mudam, ou quando a janela é mostrada de novo.
6. **Ícone do estado vazio sob demanda.** Páginas escondidas não decodificam o ícone do
   `EmptyState` até aparecerem.
7. **Tipos mais precisos** em `WindowControls.win` e `ResizeHandles.win` (`Window` em vez de
   `var`), o que permite ao compilador do QML transformar essas ligações em C++.

## O que já estava bom e ficou igual

- **Repouso:** nenhum componente desenha ou acorda o processador sem motivo; animações só
  rodam durante transições.
- **GPU:** sem camadas (`layer`), sombras desenhadas ou efeitos de shader; o desfoque é do
  KWin, que já otimiza para a tela inteira. Lotes com a janela parada não mudaram porque cada
  texto é um lote próprio no Qt e isso não depende da biblioteca.
- **Transparência:** as opacidades são as aprovadas (74% com desfoque, 95% sem). Mudar isso
  mudaria a identidade visual.
- **Hardware limitado:** o Qt escolhe a aceleração disponível (OpenGL, Vulkan) e cai para
  renderização por software sozinho. Sem o efeito de desfoque do KWin, a biblioteca já usa o
  fundo de 95%, que é o caminho mais leve. `Theme.reduceMotion` e `Theme.reduceTransparency`
  continuam disponíveis para quem quiser economizar mais.

## Como foi medido

- Ferramentas em `tests/perf/` (veja o README de lá). Cada número vem de um processo novo;
  as duas versões foram medidas uma logo depois da outra, com a mesma cena e o mesmo Qt.
- Cena: um app típico do ecossistema (barra lateral com 8 itens, barra de título com pesquisa
  e controle deslizante, 24 botões, 2 menus com 18 itens e submenu, 4 diálogos, aviso, cartão
  de progresso e uma página escondida com estado vazio e barra indeterminada).
- Ambiente: Qt 6.12.1 (PySide6), renderização por software para tempo, memória e repouso, e
  pipeline de GPU (OpenGL via Mesa sob Xvfb) para contar nós e lotes de desenho.
- A memória inclui o próprio Qt e o Python; a parte da biblioteca é a diferença entre versões.

## Limites desta medição

- **Não foi medido no notebook.** Sem Debian 13, sem GPU Intel real e sem o KWin. Os ganhos
  relativos devem se repetir, mas os números absolutos serão outros. Para medir lá:
  `tests/perf/README.md`.
- O módulo medido aqui é o QML-fonte, sem a compilação antecipada que o pacote .deb faz; no
  pacote, tudo fica um pouco mais rápido nas duas versões.
- Os 12 apps não foram medidos individualmente: eles dependem de partes em C++ que não
  compilam neste ambiente.
