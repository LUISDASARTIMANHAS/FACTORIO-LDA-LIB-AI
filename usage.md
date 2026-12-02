# Guia de uso da API Lua

Este arquivo cataloga todas as funções públicas Lua implementadas pela LDA-LIB-AI. Os algoritmos são independentes das APIs de jogo e podem ser chamados por scripts Lua do mod consumidor.

## Carregar a biblioteca no Factorio

Em um arquivo Lua do seu mod, carregue o ponto de entrada público usando o nome definido em `info.json`:

```lua
local LDA_AI = require("__LDA-LIB-AI__/init")
```

Os algoritmos de navegação ficam disponíveis em `LDA_AI.navigation`.

As funções registram início e conclusão nos logs do Factorio usando `log()`, sem despejar matrizes ou grids completos. Entradas inválidas são registradas e interrompem a chamada com `error()`; resultados normais como `no_path` são registrados e retornados como status.

## Estatísticas do runtime

Durante o jogo, o painel pode ser aberto pelo botão **Estatísticas** na barra superior. Use **Atualizar** para reler os contadores registrados. As métricas de navegação são registradas automaticamente.

### `LDA_AI.statistics.increment(name, amount)`

Adiciona um valor a um contador agregado da partida. Sistemas adicionais podem usar esta função para expor suas próprias métricas no painel.

**Parâmetros**

- `name` (`string`, obrigatório): identificador de 1 a 100 caracteres, contendo apenas letras, dígitos, pontos, sublinhados ou hífens.
- `amount` (`number`, opcional): valor finito e não negativo a adicionar. O padrão é `1`.

**Retorno**

- `true` quando a métrica é armazenada no runtime do Factorio.
- `false` quando chamada fora do runtime.
- Nome ou incremento inválido, estado armazenado inválido ou estouro numérico são registrados com `log()` e causam erro Lua via `error()`.

As métricas são globais para a partida e persistem no save.

```lua
local LDA_AI = require("__LDA-LIB-AI__/init")

LDA_AI.statistics.increment("agents.created")
LDA_AI.statistics.increment("agents.decisions", 3)
```

## Navegação

### `LDA_AI.navigation.dijkstra.find_shortest_path(weights, source, destination, options)`

Calcula o caminho de menor custo entre dois vértices usando Dijkstra.

**Parâmetros**

- `weights` (`table`): matriz quadrada de adjacência. Os índices dos vértices começam em `1`; `0` representa ausência de aresta e valores positivos representam o custo da aresta.
- `source` (`integer`): índice do vértice de origem.
- `destination` (`integer`): índice do vértice de destino.
- `options` (`table`, opcional): opções da busca. `capture` (`boolean`, opcional) habilita o rastreamento e usa `false` por padrão.

**Retorno**

- Em caso de sucesso, retorna uma tabela:
  - `path` (`table`): sequência de índices do vértice inicial ao destino, incluindo ambos.
  - `cost` (`number`): custo total do caminho.
  - `distances` (`table`): custos mínimos encontrados a partir da origem. Vértices inalcançáveis não aparecem na tabela.
  - `previous` (`table`): predecessor de cada vértice alcançado, quando houver.
  - `trace` (`table`, somente com `capture = true`): sequência determinística dos vértices visitados, do primeiro ao destino ou ao fim da busca; não é incluído nas chamadas normais.
- Se não houver rota, retorna `nil, "no_path"`.
- Matriz inválida, índices fora do intervalo ou pesos negativos/não finitos são registrados com `log()` e causam erro Lua via `error()`. Peso zero significa ausência de aresta, não uma aresta de custo zero.

**Exemplo**

```lua
local LDA_AI = require("__LDA-LIB-AI__/init")
local weights = {
    {0, 4, 1, 0},
    {4, 0, 2, 1},
    {1, 2, 0, 5},
    {0, 1, 5, 0}
}

local result, err = LDA_AI.navigation.dijkstra.find_shortest_path(weights, 1, 4)
if result then
    -- Rota mínima: 1 -> 3 -> 2 -> 4; custo total: 4.
    for _, vertex in ipairs(result.path) do
        log("Vertice: " .. vertex)
    end
    log("Custo: " .. result.cost)
elseif err == "no_path" then
    log("Nao existe rota entre os vertices.")
end

local traced, trace_error = LDA_AI.navigation.dijkstra.find_shortest_path(
    weights,
    1,
    4,
    {capture = true}
)
if traced then
    -- traced.trace contem a sequencia ordenada dos vertices visitados.
    for _, vertex in ipairs(traced.trace) do
        log("Vertice visitado: " .. vertex)
    end
end
```

### `LDA_AI.navigation.astar.find_path(grid, start, goal, options)`

Encontra uma rota de custo mínimo em um grid usando A* e a distância de Manhattan como heurística. A busca permite movimentos ortogonais (cima, baixo, esquerda e direita), cada um com custo `1`.

**Parâmetros**

- `grid` (`table`): matriz retangular. Cada célula deve ser `0` (livre) ou `1` (obstáculo).
- `start` (`table`): coordenada de início no formato `{row = numero, column = numero}`.
- `goal` (`table`): coordenada de destino no mesmo formato.
- `options` (`table`, opcional): opções da busca. `capture` (`boolean`, opcional) habilita o rastreamento e usa `false` por padrão.
- As coordenadas e os índices do grid começam em `1`.

**Retorno**

- Em caso de sucesso, retorna uma tabela:
  - `path` (`table`): sequência de coordenadas `{row, column}`, incluindo início e destino.
  - `cost` (`number`): quantidade mínima de movimentos.
  - `expanded` (`integer`): quantidade de células expandidas.
  - `trace` (`table`, somente com `capture = true`): sequência determinística das células expandidas, incluindo início e destino em uma rota encontrada; não é incluído nas chamadas normais.
- Se o início ou destino estiver fora do grid ou em um obstáculo, retorna `nil, "invalid_endpoint"`.
- Se não houver rota, retorna `nil, "no_path"`.
- Grid inválido, coordenadas malformadas ou células diferentes de `0` e `1` são registrados com `log()` e causam erro Lua via `error()`.

**Exemplo**

```lua
local LDA_AI = require("__LDA-LIB-AI__/init")
local grid = {
    {0, 0, 0, 0},
    {1, 1, 0, 1},
    {0, 0, 0, 0}
}

local result, err = LDA_AI.navigation.astar.find_path(
    grid,
    {row = 1, column = 1},
    {row = 3, column = 4}
)

if result then
    for _, position in ipairs(result.path) do
        log("Celula: " .. position.row .. ", " .. position.column)
    end
    log("Movimentos: " .. result.cost)
elseif err == "no_path" then
    log("Nao existe rota ate o destino.")
elseif err == "invalid_endpoint" then
    log("O inicio ou destino e invalido ou esta bloqueado.")
end

local traced, trace_error = LDA_AI.navigation.astar.find_path(
    grid,
    {row = 1, column = 1},
    {row = 3, column = 4},
    {capture = true}
)
if traced then
    -- traced.trace contem as celulas expandidas em ordem deterministica.
    for _, position in ipairs(traced.trace) do
        log("Celula expandida: " .. position.row .. ", " .. position.column)
    end
end
```

## Demonstração jogável no runtime

A demonstração é acionada por comando e não altera o mapa além de criar um marcador temporário próprio do mod.

```text
/lda-ai-demo grade astar
/lda-ai-demo grade dijkstra
/lda-ai-demo mundo astar
/lda-ai-demo mundo dijkstra
/lda-ai-demo cancel
```

No cenário `grade`, a demonstração usa uma grade fixa com início e destino conhecidos. No cenário `mundo`, selecione uma entidade antes de executar o comando; o início é a posição do jogador e o destino é a posição da entidade selecionada.

Validação manual:

1. Inicie uma partida com o mod ativo.
2. Execute um dos quatro pares cenário/algoritmo.
3. Confirme que os marcadores mostram a ordem de visita e a linha mostra a rota final.
4. Confirme que o marcador percorre a rota a uma velocidade fixa e é removido ao concluir.
5. Teste destino bloqueado ou inexistente; o sistema deve informar o motivo e não iniciar o movimento.
6. Execute `/lda-ai-demo cancel` durante uma demonstração ativa.

Não há validação in-game declarada até que esses comandos sejam executados em uma partida real.

## Atualização deste guia

Ao adicionar, modificar ou remover uma função pública, atualize esta página na mesma alteração. Funções auxiliares locais não fazem parte da API pública e não precisam ser listadas.
