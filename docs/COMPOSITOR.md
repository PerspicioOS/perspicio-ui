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
   janela, para o borrado não "vazar" nos cantos transparentes. A região é recalculada
   (com 40 ms de folga) quando a janela muda de tamanho ou de estado.
4. O resultado vai para `Theme.blur`. Com desfoque, o fundo fica a **74%**; sem desfoque, a
   **95%**, para o texto continuar legível sobre qualquer coisa que esteja atrás.

No Wayland, o KF6WindowSystem usa o protocolo de desfoque do KDE; no X11, a propriedade
`_KDE_NET_WM_BLUR_BEHIND_REGION`. O código é o mesmo do Fine e do Iris, que já foram testados
no notebook com Debian 13 + KDE Plasma.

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

- **Várias janelas:** `Theme.blur` é global. Se um app abrir duas janelas e só uma tiver
  desfoque, as duas usam o fundo de 74%. Hoje nenhum app abre várias janelas.
- **Fundo escurecido dos diálogos**: tem cantos de 18 mesmo com a janela maximizada (igual ao
  Fine e ao Iris). Mudar isso alteraria a aparência aprovada; fica para decisão futura.
- A sombra depende do tema de decoração do KWin e não é controlada pela biblioteca.
