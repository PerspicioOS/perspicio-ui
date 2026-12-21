# Medição de desempenho do Perspicio UI

Ferramentas usadas para comparar a 0.1.1 com a 0.1.0 (resultados em `docs/PERFORMANCE.md`).
Elas usam o PySide6 só para carregar o QML; a biblioteca medida é sempre o módulo indicado.

| Arquivo | O que faz |
|---|---|
| `scene.qml` | app típico: barra lateral, barra de título, 24 botões, 2 menus, 4 diálogos, aviso, cartão de progresso e uma página escondida com estado vazio e barra indeterminada |
| `perf.py` | um processo novo por medição: abertura, memória, objetos, repouso, menu, diálogo |
| `gpu.py` | conta nós e lotes de desenho da GPU (`QSG_RENDERER_DEBUG=render`) |
| `bench.py` | roda tudo N vezes e imprime as medianas em JSON |
| `stage.py` | monta uma cópia do módulo sem o plugin C++ (para comparar versões de fontes QML) |

## No notebook (Debian 13, com o Perspicio UI instalado)

```sh
# PySide6 do próprio Debian (usa o mesmo Qt do sistema, então carrega o módulo instalado).
# Os nomes dos pacotes não foram conferidos aqui: procure com "apt search pyside6".
cd tests/perf
python3 bench.py /usr/lib/x86_64-linux-gnu/qt6/qml instalado 11
```

Para comparar duas versões a partir do código: `python3 stage.py <raiz-da-versão> /tmp/vX` e
`python3 bench.py /tmp/vX vX 11` para cada uma, uma logo depois da outra.

`gpu.py` precisa de uma tela (ou `xvfb-run`). As medidas de repouso usam 3 s; para números
mais finos, aumente o tempo em `perf.py`.
