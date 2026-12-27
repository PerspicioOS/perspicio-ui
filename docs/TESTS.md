# Testes do Perspicio UI 0.1.5

## Testes automatizados (no projeto)

| Teste | O que verifica | Como rodar |
|---|---|---|
| `native` (QtTest, C++) | região arredondada do desfoque (cantos, simetria, raio limitado) e leitura do `kdeglobals` (6 casos + arquivo ausente) | `ctest -R native` (roda também ao gerar o .deb) |
| `blur` (QtTest, C++) | região inteira nos cantos retos, geometria agrupada, atualização sem mouse (QWindow e Qt Quick software), descoberta inicial, reconsulta limitada, troca de janela | `ctest -R blur` (roda também ao gerar o .deb) |
| `no_test_hooks_in_runtime` (CMake) | o plugin distribuído não contém a simulação de disco lento | `ctest -R no_test_hooks` |
| `filedialog` (QtTest, C++) | desde a 0.1.4, a consulta de nome fora da linha da interface e a condição de corrida da leitura (dados e seleção descartados ao mudar de pasta, navegação rápida, descarte de leituras antigas, sobrescrita sem depender de filtros); leitura de pastas (ordem natural, arquivos especiais, ocultos, cancelamento), locais e dispositivos, modelo (filtros em memória, seleção, nomes ao salvar), disco lento sem travar, troca de pasta no meio da leitura, 20.000 arquivos sem travar, linhas de leitura que terminam sozinhas, ícones | `ctest -R filedialog` |
| `quick` (Qt Quick Test) | valores do tema iguais aos do Fine/Iris, claro e escuro, vidro 74/95%, animações reduzidas, botões com mouse e teclado, avisos, progresso, diálogos (seleção do nome sem extensão, texto vazio recusado), barra lateral, estado vazio, separador e, desde a 0.1.1, os comportamentos de economia (animação só na tela, contorno e diálogos sob demanda, ícones sob demanda) e, desde a 0.1.3, o `PFileDialog` (modos, filtros, teclado, seleção múltipla, sobrescrita, cancelamento, última pasta e, desde a 0.1.4, Open, Save e SelectFolder bloqueados durante a leitura e a consulta de nome, sobrescrita ligada à leitura). 76 casos | `ctest -R quick --output-on-failure` |

## Candidata 0.1.5~teste1 (26/12/2026)

Compilação Release do módulo com Qt 6.8.2, KF6WindowSystem e KWayland no Debian 13;
o módulo e os testes foram compilados com CMake/Ninja. A Gallery não foi compilada
nesta revisão, pois não é necessária para validar a biblioteca nos apps nativos.

- `ctest --output-on-failure`: 5/5 grupos (native, blur, filedialog, quick,
  no_test_hooks_in_runtime). O teste de desfoque usa KWindowEffects simulado e os
  ciclos de atualização reais do Qt, incluindo o renderizador software.
- O pacote local amd64 foi extraído em uma pasta isolada, seus arquivos foram
  conferidos e o teste do tema foi executado contra a cópia instalada: 10/10
  incluindo a preparação e a limpeza.
- A versão Debian `0.1.5~teste1` é maior que 0.1.4 e menor que 0.1.5. Isso permite
  testar por instalação local e receber posteriormente a versão oficial pelo
  atualizador normal, sem ter que forçar uma reinstalação.
- Pendente antes de publicar: validar o desfoque quadro a quadro na Perspicio Shell
  real com KWin/Wayland, especialmente PConfig e Pulse (software), Fine, PNotes,
  PMusic, restauração e tela cheia, sem mover o mouse; confirmar também consumo e
  comportamento em monitores com escala diferente. O ambiente offscreen não
  reproduz o desfoque efetivo nem o protocolo Wayland do compositor.

O pacote de ensaio é privado, montado a partir da instalação CMake; não é uma
release assinada/atestada pelo fluxo oficial. O código-fonte permanece preparado
para o empacotamento Debian normal.

## O que foi executado na revisão da 0.1.4

| # | Teste | Resultado |
|---|---|---|
| 1 | `no_test_hooks_in_runtime` (novo): o plugin distribuído não contém a simulação de disco lento | ✓ na revisão; na 0.1.4 anterior acusa o símbolo e a variável de ambiente |
| 2 | `filedialog` (C++), com 8 testes novos: geração da leitura, consulta de nome fora da linha da interface (filtrado, oculto, pasta, criado depois), consulta lenta sem travar, respostas descartadas ao navegar, recarregar, substituir ou cancelar | ✓ 32 passaram, 1 pulado (pasta sem permissão, aqui se roda como root) |
| 3 | Testes QML do `PFileDialog`, com 10 novos: sobrescrita invalidada ao navegar, recarregar e fechar; confirmação bloqueada durante a consulta; resposta descartada ao navegar, mudar o nome ou fechar; arquivo e pasta criados depois da leitura; duplo clique durante a leitura | ✓ 38/38 |
| 4 | **Controle:** os testes QML novos contra a 0.1.4 anterior | falham os 8 dos problemas desta revisão |
| 5 | Repetição: 23 rodadas dos testes QML, 15 delas com três processos ocupando a CPU | ✓ 23/23 |
| 6 | Os 40 testes QML dos outros componentes | ✓ 40/40 |
| 7 | Pixel a pixel com a 0.1.4 anterior (6 cenários do `PFileDialog`) | ✓ 0 pixels diferentes |

Dois testes de salvar da 0.1.3 passaram a esperar a resposta (`tryCompare`), porque salvar agora
consulta o disco fora da linha da interface; as verificações são as mesmas. Os testes QML da 0.1.4
deixaram de usar o atraso artificial: teclado e mouse são entregues por `sendKey`/`sendClick`
(só no executável de testes), sem rodar a fila de eventos.

## O que foi executado na 0.1.4

Base: tag `v0.1.3` (commit `c0975eb`). Mesmo ambiente das versões anteriores (Qt 6.4.2 do
Ubuntu, sem Debian 13).

| # | Teste | Resultado |
|---|---|---|
| 1 | Compilação completa, Qt 6.4.2* | ✓ sem erros nem avisos |
| 2 | `filedialog` (C++), com 5 testes novos de condição de corrida | ✓ 24 passaram, 1 pulado (pasta sem permissão, aqui se roda como root) |
| 3 | Testes QML do `PFileDialog`, com 7 novos (Open, Save e SelectFolder durante a leitura, navegação rápida, sobrescrita com filtros e ocultos, teclas permitidas) | ✓ 27/27 |
| 4 | **Controle:** os testes novos rodados contra o código da 0.1.3 | falham onde havia o defeito (2 em C++, 5 em QML) |
| 5 | Repetição: 8 rodadas dos testes QML, 3 delas com a CPU ocupada; 5 rodadas dos testes C++ de corrida | ✓ sempre iguais |
| 6 | Pixel a pixel 0.1.3 × 0.1.4 do `PFileDialog` (6 cenários, claro e escuro, pastas carregadas) | ✓ 0 pixels diferentes |
| 7 | Pasta com 20.000 arquivos | ✓ lida em ~100 ms, maior pausa da interface ~11 ms (igual à 0.1.3) |

\* Cópia ajustada ao Qt 6.4, como nas versões anteriores; o projeto continua exigindo Qt 6.7 ou
mais novo.

## O que foi executado na 0.1.3

Mesmo ambiente das versões anteriores (Ubuntu 24.04 com Qt 6.4.2, mais Qt 6.12.1 via PySide6),
sem Debian 13: o acesso aos servidores do Debian continua bloqueado aqui.

| # | Teste | Resultado |
|---|---|---|
| 1 | Compilação completa (módulo, Gallery, testes), Qt 6.4.2* | ✓ sem erros nem avisos |
| 2 | Testes C++ `native`, `blur` e `filedialog` (novo, 20 casos) | ✓ todos (1 pulado: pasta sem permissão, pois aqui se roda como root) |
| 3 | Testes QML do `PFileDialog` (18 casos) no módulo compilado, Qt 6.4.2* | ✓ 20/20 (com início e fim) |
| 4 | Os 40 testes QML anteriores contra a 0.1.3, Qt 6.12.1 | ✓ 40/40 |
| 5 | Pasta com 20.000 arquivos | ✓ lida em ~150 ms, maior pausa da interface ~11 ms |
| 6 | Disco lento simulado (1,2 s por leitura) | ✓ a interface continua respondendo; nada espera o disco |
| 7 | Pixel a pixel 0.1.2 × 0.1.3, 8 páginas da Gallery, claro e escuro | ✓ 0 pixels diferentes em 16 telas |
| 8 | Compatibilidade: `qmllint` nos 12 apps atuais contra a 0.1.2 e a 0.1.3 | ✓ 0 avisos novos |
| 9 | Capturas do `PFileDialog` em todos os modos, claro e escuro | ✓ conferidas |

\* No Qt 6.4 a versão mínima foi rebaixada numa cópia só para testar; o `GlassDialog` precisou
de um import a mais nessa cópia (no Qt 6.8 do Debian 13 não precisa). O projeto continua
exigindo Qt 6.7 ou mais novo.

## O que foi executado na 0.1.1

Ambiente: Ubuntu 24.04 (Qt 6.4.2 do sistema) + Qt 6.12.1 (via PySide6), sem tela física.
**Não foi possível usar o Debian 13 nem o Qt 6.8**: o acesso aos servidores do Debian e do Qt
continua bloqueado neste ambiente. Por isso o pacote .deb não foi gerado aqui.

| # | Teste | Resultado |
|---|---|---|
| 1 | Compilação completa (módulo, Gallery, testes) com CMake + Ninja, Qt 6.4.2* | ✓ sem erros nem avisos |
| 2 | Testes C++ `native` (região do desfoque, leitura do kdeglobals): 13 casos | ✓ 13/13 |
| 3 | Teste C++ `blur` novo (envio da região ao KWin, com o KWin simulado) | ✓ 2/2 |
| 4 | Testes QML no Qt 6.12.1: os 31 da 0.1.0 + 9 novos de economia | ✓ 40/40 |
| 5 | Os testes novos rodados contra a 0.1.0, como controle | falham onde houve mudança, como esperado |
| 6 | **Pixel a pixel com o Fine 0.1.3** (8 cenas, claro e escuro) | ✓ 0 pixels diferentes |
| 7 | **Pixel a pixel com o Iris 0.1.0** (8 cenas, claro e escuro) | ✓ 0 pixels diferentes |
| 8 | **Pixel a pixel com a 0.1.0**: 10 páginas da Gallery (claro e escuro), foco pelo teclado, menu aberto | ✓ iguais, exceto a fase da barra indeterminada animada (varia também entre duas execuções da 0.1.0) |
| 9 | **Compatibilidade com os 12 apps**: `qmllint` em todos os arquivos QML de cada app contra a 0.1.0 e a 0.1.1 | ✓ 0 avisos novos (os 3.227 existentes são dos tipos C++ dos próprios apps, que o lint não enxerga, e são iguais nas duas versões) |
| 10 | Controle do item 9: remover de propósito `danger` e `accessibleName` | ✓ detectado em Fine, PCalc, PImage e outros |
| 11 | Comparação de desempenho 0.1.0 × 0.1.1 (11 processos por medida) | ✓ ver [PERFORMANCE.md](PERFORMANCE.md) |
| 12 | `dpkg-buildpackage` da receita (cópia ajustada ao Qt 6.4*) | ✓ dois pacotes, testes C++ rodando no build |

\* No Qt 6.4 a versão mínima foi rebaixada numa cópia só para testar a compilação e o
empacotamento. O projeto exige Qt 6.7 ou mais novo, e **esses pacotes de teste não foram
entregues**: um módulo QML compilado com um Qt não funciona com outro.

## O que NÃO foi testado (fazer no notebook)

- **0.1.3:** o `PFileDialog` com pendrive e HD externo de verdade, no Wayland do KDE, e a
  compilação automática no GitHub (que agora roda também o teste `filedialog`).

- **Gerar o .deb da 0.1.1 no Debian 13** (`./build-deb.sh`) e **abrir os 12 apps** com ele
  instalado. A compatibilidade foi verificada por análise do QML de cada app, não rodando os
  apps (as partes em C++ deles não compilam neste ambiente).
- Medir no próprio notebook com GPU Intel e KWin (`tests/perf/README.md`).
- O **desfoque real do KWin** (Wayland e X11): o ambiente de teste não tem compositor.
  O código do desfoque é o mesmo do Fine e do Iris, que já funcionam no notebook.
- Arrastar, redimensionar, minimizar e maximizar de verdade.
- Leitor de tela (Orca) e navegação completa pelo teclado numa sessão real.
- Animações reduzidas lidas do KDE ao vivo (a leitura do arquivo foi testada; a reação na
  hora, não).
- Escalas de tela de 125% a 200%.

### Roteiro sugerido no notebook

1. `./build-deb.sh` e instalar os dois pacotes.
2. Abrir `perspicio-ui-gallery`; passar por todas as páginas no tema claro e no escuro.
3. Conferir o desfoque com uma janela colorida atrás (página "Formas e transparência"
   mostra se o desfoque está ativo).
4. Na página "Botões", apertar Tab e avaliar o contorno de foco (proposta).
5. Página "Propostas (0.1.0)": aprovar ou pedir ajustes em cada item.
6. Configurações do KDE → Animações → Instantânea: a página "Animações" deve mostrar
   "reduzidas" sem reiniciar a Gallery.
7. `cd obj-x86_64-linux-gnu && ctest --output-on-failure` (inclui os testes QML).

## Limitações conhecidas

1. **Desfoque só no KWin.** Em outro compositor o fundo fica a 95%. Veja
   [COMPOSITOR.md](COMPOSITOR.md).
2. **`Theme.blur` é global** para compatibilidade com consumidores antigos; a moldura
   padrão da GlassWindow usa a disponibilidade da própria janela.
3. **Ícones de barra são caracteres Unicode**; a aparência depende da fonte instalada.
4. **Contorno de foco, caixa de seleção, botão de alternância, dica de ferramenta e diálogos
   de informação, alerta e erro** são propostas: aguardam aprovação visual (os quatro últimos
   ficam fora do módulo).
5. **Fundo escurecido dos diálogos** mantém cantos de 18 com a janela maximizada (igual ao
   Fine e ao Iris).
6. **Arquivo `kdeglobals` criado depois** que o app abriu só é observado após reiniciar o app.
7. **Atalho de Enter**: um `Shortcut` do app vence o Enter de um botão focado (o Espaço
   continua funcionando).
8. **Traduções**: os textos usam `qsTr`, mas ainda não há arquivos de tradução; o idioma é
   português.

## Candidata 0.1.5~teste2

- Qt 6.8.2, KF6WindowSystem 6.13 e KWayland 6.3.4 em Debian 13 amd64.
- `ctest --output-on-failure`: 5/5 grupos aprovados. Teste de blur: 12/12
  (inclui preparação e limpeza). Os testes novos inspecionam a região no
  primeiro quadro maximizado e no primeiro quadro redimensionado.
- Controle: os mesmos dois testes novos com a implementação da tentativa
  0.1.5~teste1 falharam (região antiga em ambos os primeiros quadros).
- Pacote extraído e integridade de 37 arquivos verificada. Sem símbolos
  indefinidos ou biblioteca faltante na inspeção de vínculos em Debian 13.
  Teste QML de tema contra a instalação extraída: 10/10.
- Pendente: execução visual real e nova captura WAYLAND_DEBUG para validar
  atomicidade do protocolo. O ambiente de compilação não permite sockets
  Unix do Wayland. Não publicado; Gallery não compilada.

## Versão estável 0.1.5

- A implementação da candidata 0.1.5~teste2 foi mantida integralmente.
  A correção visual foi aprovada pelo usuário em seu computador.
- Apenas o versionamento do pacote e a documentação foram atualizados.
  Os resultados da candidata acima são históricos; a compilação oficial
  Debian 13 deve ser realizada pelo workflow de release.
- Não se afirma uma nova captura do protocolo Wayland nem uma nova
  validação completa da Gallery no ambiente real.
