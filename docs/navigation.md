# Algoritmos de navegação

O catálogo completo das funções públicas e dos exemplos está em [usage.md](../usage.md). Os algoritmos podem ser carregados pela API pública da biblioteca:

```lua
local LDA_AI = require("__LDA-LIB-AI__/init")
local dijkstra = LDA_AI.navigation.dijkstra
local astar = LDA_AI.navigation.astar
```

## Dijkstra

`find_shortest_path(weights, source, destination)` recebe uma matriz quadrada de adjacência. Os vértices usam índices Lua iniciados em 1; `0` representa ausência de aresta e pesos positivos representam custos. Pesos negativos não são aceitos.

```lua
local weights = {
    {0, 4, 1, 0},
    {4, 0, 2, 1},
    {1, 2, 0, 5},
    {0, 1, 5, 0}
}

local result, err = dijkstra.find_shortest_path(weights, 1, 4)
if result then
    -- result.path = {1, 3, 2, 4}
    -- result.cost = 4
else
    -- err == "no_path"
end
```

O resultado contém `path`, `cost`, `distances` e `previous`. Vértices inalcançáveis não aparecem em `distances` ou `previous`. Matrizes vazias, não quadradas ou com pesos inválidos geram erro.

## A*

`find_path(grid, start, goal)` recebe um grid retangular de `0` (livre) e `1` (obstáculo). Coordenadas são tabelas `{row = ..., column = ...}` e usam índices Lua iniciados em 1. A busca usa vizinhança ortogonal e custo unitário por movimento.

```lua
local grid = {
    {0, 0, 0, 0},
    {1, 1, 0, 1},
    {0, 0, 0, 0}
}

local result, err = astar.find_path(
    grid,
    {row = 1, column = 1},
    {row = 3, column = 4}
)
if result then
    -- result.path contém as coordenadas da rota, incluindo início e destino.
    -- result.cost é a quantidade mínima de movimentos.
else
    -- err é "invalid_endpoint" ou "no_path".
end
```

O resultado contém `path`, `cost` e `expanded` (quantidade de células expandidas). Grids vazios, irregulares ou com valores diferentes de `0` e `1` geram erro.
