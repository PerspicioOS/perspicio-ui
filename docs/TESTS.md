# Testes do Perspicio UI 0.1.0

## Testes automatizados (no projeto)

| Teste | O que verifica | Como rodar |
|---|---|---|
| `native` (QtTest, C++) | região arredondada do desfoque (cantos, simetria, raio limitado) e leitura do `kdeglobals` (6 casos + arquivo ausente) | `ctest -R native` (roda também ao gerar o .deb) |
| `quick` (Qt Quick Test) | valores do tema iguais aos do Fine/Iris, claro e escuro, vidro 74/95%, animações reduzidas, botões com mouse e teclado, avisos, progresso, diálogos (seleção do nome sem extensão, texto vazio recusado), barra lateral, estado vazio, separador. 31 casos | `ctest -R quick --output-on-failure` |

## O que foi executado nesta entrega

Ambiente disponível: Ubuntu 24.04 (Qt 6.4.2 do sistema) + Qt 6.12.1 (via PySide6), sem tela
(renderização offscreen por software). **Não foi possível usar o Debian 13 nem o Qt 6.8**:
o acesso aos servidores do Debian e do Qt estava bloqueado neste ambiente.

| # | Teste | Resultado |
|---|---|---|
| 1 | Compilação completa (módulo, Gallery, testes) com CMake + Ninja, Qt 6.4.2* | ✓ sem erros nem avisos |
| 2 | Testes C++ (`native`): 13 casos | ✓ 13/13 |
| 3 | Testes QML (`quick`) no Qt 6.12.1, com o C++ substituído por simulações | ✓ 31/31 |
| 4 | **Comparação pixel a pixel com o Fine 0.1.3**: barra lateral, barra de título, botões, pesquisa, slider, estado vazio, progresso, aviso, confirmação, entrada de texto, menu com submenu e item desabilitado; claro e escuro (8 cenas) | ✓ 0 pixels diferentes |
| 5 | **Comparação pixel a pixel com o Iris 0.1.0**: estado vazio, estado de erro, Sobre, confirmação sem vermelho; claro e escuro (8 cenas) | ✓ 0 pixels diferentes |
| 6 | Renderização das 10 páginas da Gallery e do app de exemplo | ✓ sem erros de QML |
| 7 | `qmllint` (Qt 6.12) no módulo | ✓ só avisos de estilo, nenhum erro |
| 8 | Instalação (`cmake --install`) no caminho do Debian `/usr/lib/x86_64-linux-gnu/qt6/qml/Perspicio/UI` | ✓ |
| 9 | `dpkg-buildpackage` gerando os dois pacotes (com `-d` e Qt 6.4*) e conferência do conteúdo e das dependências | ✓ |

\* No Qt 6.4 a versão mínima foi rebaixada numa cópia só para testar a compilação e o
empacotamento. O projeto exige Qt 6.7 ou mais novo, e **esses pacotes de teste não foram
entregues**: um módulo QML compilado com um Qt não funciona com outro.

## O que NÃO foi testado (fazer no notebook)

- Compilar e gerar os .deb no Debian 13 (`./build-deb.sh`).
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
2. **`Theme.blur` é global**: apps com várias janelas usam o mesmo nível de transparência
   em todas.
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
