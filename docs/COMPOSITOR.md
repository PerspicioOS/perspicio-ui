# Transparência, desfoque e compositor

O efeito Liquid Glass é feito por partes. Algumas dependem só do Qt e funcionam em qualquer
ambiente; outras dependem do **compositor** (o programa que desenha as janelas na tela, que no
KDE Plasma é o KWin).

## O que depende de quê

| Efeito | Quem faz | KWin no Wayland | KWin no X11 | Outro compositor (GNOME, Sway…) | Sem compositor (X11 puro) |
|---|---|---|---|---|---|
| Janela sem moldura do sistema | Qt | ✓ | ✓ | ✓ | ✓ |
| Cantos arredondados | Qt (QML) | ✓ | ✓ | ✓ | cantos ficam pretos |
| Fundo translúcido | Qt + compositor | ✓ | ✓ | ✓ | fica opaco |
| **Desfoque do que está atrás** | **KWin** (via KF6WindowSystem) | ✓ | ✓ | ✗ → fundo a 95% | ✗ → fundo a 95% |
| Mover e redimensionar a janela | Qt (`startSystemMove`/`startSystemResize`) | ✓ | ✓ | ✓ | ✓ |
| Sombra da janela | compositor | conforme o tema do KWin | conforme o tema do KWin | conforme o compositor | — |

## Como o desfoque funciona

1. A `GlassWindow` cria um `WindowBlur` (C++) apontando para ela mesma.
2. O `WindowBlur` pergunta ao KWin se o efeito de desfoque está disponível
   (`KWindowEffects::isEffectAvailable(BlurBehind)`).
3. Se estiver, pede o desfoque numa **região com os cantos arredondados** do mesmo raio da
   janela, para o borrado não "vazar" nos cantos transparentes. Com cantos retos, pede
   a superfície inteira (`QRegion()`, conforme a API de KWindowEffects), sem fixar
   o tamanho anterior. Alterações de largura, altura e raio são agrupadas no próximo
   ciclo de eventos, sem a espera fixa de 40 ms.
4. A região passa a valer junto ao próximo quadro. Solicitamos um quadro novo, mesmo
   sem entrada do usuário. No Qt Quick software em Wayland, depois do quadro a
   KWayland confirma também o estado pendente da superfície, sem depender de haver
   pixels alterados. A descoberta do efeito começa antes e tem reconsultas limitadas;
   não há um ciclo contínuo em repouso.
5. A moldura de cada `GlassWindow` considera seu próprio `blurAvailable`. **74%** com
   desfoque, **95%** sem desfoque ou com transparência reduzida. `Theme.blur` e
   `Theme.windowBg` continuam disponíveis para compatibilidade.

No Wayland, o KF6WindowSystem usa o protocolo de desfoque do KDE; no X11, a propriedade
`_KDE_NET_WM_BLUR_BEHIND_REGION`. No pacote Debian 0.1.5, o KWayland é uma
dependência para a confirmação explícita no backend software. Em compilações AUTO sem
KWayland, o pedido de quadro continua ativo, mas sem essa confirmação adicional.

## Alternativas quando o efeito não existe

- **Sem desfoque** (outro compositor, efeito desligado nas configurações do KDE, compilado com
  `PERSPICIO_UI_BLUR=OFF`): o fundo fica a 95%. Nada quebra; a janela só fica mais firme.
- **Transparência reduzida** (`Theme.reduceTransparency = true`): mesmo resultado, por escolha
  do usuário ou do app.
- **Sem KF6WindowSystem na compilação**: o `WindowBlur` vira um objeto vazio, `available`
  fica falso e vale a regra acima.

## O que evitamos de propósito

- Nada de desenhar o desfoque "na mão" capturando a tela: é lento, quebra no Wayland e é um
  risco de privacidade.
- Nada de mexer em configurações do KWin ou arquivos do sistema.
- Nada de forçar efeitos que o usuário desligou.

## Limitações conhecidas

- **Compatibilidade:** `Theme.blur` continua global para código legado que usa
  diretamente `Theme.windowBg`; a moldura padrão da `GlassWindow` é independente.
- **Disponibilidade do efeito:** KWindowEffects não expõe uma notificação pública de
  disponibilidade. Se o usuário desligar/religar o efeito durante uma sessão, o estado
  da biblioteca é reavaliado na próxima mudança/exposição da janela.
- **Fundo escurecido dos diálogos**: tem cantos de 18 mesmo com a janela maximizada (igual ao
  Fine e ao Iris). Mudar isso alteraria a aparência aprovada; fica para decisão futura.
- A sombra depende do tema de decoração do KWin e não é controlada pela biblioteca.

## Sincronização com o primeiro quadro (0.1.5~teste2)

O trace de um cliente Wayland confirmou que a janela de 1000x680 cresceu para
1366x740, porém o desfoque de 1000x680 foi enviado junto do primeiro buffer
maximizado. A região correta, enviada cerca de 40 ms depois, permaneceu
pendente no protocolo até outro commit da superfície (1,07 s e 2,01 s em
duas transições).

Em janelas Qt Quick, `WindowBlur` agora prepara a região em `afterAnimating`,
na thread GUI e antes da sincronização/desenho. O timer de 0 ms apenas pede
um quadro se não houver um em curso. O estado nativo maximizado/fullscreen
usa a região inteira, sem depender da atualização do binding QML do raio.
No backend software, a finalização sem buffer após `frameSwapped` continua
limitada ao quadro que alterou a região. Nada solicita quadros periódicos.

A regressão offscreen verifica o estado no primeiro `beforeFrameBegin`;
a validação real ainda requer comparação da captura visual e um novo trace
Wayland. A alteração não modifica KWin nem os efeitos do compositor.
