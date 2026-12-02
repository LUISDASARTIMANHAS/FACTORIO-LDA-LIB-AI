local logger = require("algorithms.logger")
local adapter = require("runtime.navigation_adapters")

local M = {}

local FIXED_GRID = {
    {0, 0, 0, 0, 0},
    {1, 1, 0, 1, 0},
    {0, 0, 0, 1, 0},
    {0, 1, 0, 0, 0},
    {0, 0, 0, 1, 0}
}

local function copy_grid()
    logger.write("runtime.navigation_fixture.copy_grid", "copiando fixture")
    local copy = {}
    for row = 1, #FIXED_GRID do
        copy[row] = {}
        for column = 1, #FIXED_GRID[row] do
            copy[row][column] = FIXED_GRID[row][column]
        end
    end
    logger.write("runtime.navigation_fixture.copy_grid", "fixture copiada")
    return copy
end

function M.get_fixed_grid()
    logger.write("runtime.navigation_fixture.get_fixed_grid", "iniciando consulta")
    local grid = copy_grid()
    logger.write("runtime.navigation_fixture.get_fixed_grid", "consulta concluida")
    return grid
end

function M.get_fixture()
    logger.write("runtime.navigation_fixture.get_fixture", "iniciando consulta")
    local grid = copy_grid()
    local graph = adapter.grid_to_graph(grid)
    logger.write("runtime.navigation_fixture.get_fixture", "consulta concluida")
    return {
        grid = grid,
        origin = {x = 0, y = 0},
        width = 5,
        height = 5,
        start = {row = 1, column = 1},
        goal = {row = 5, column = 5},
        graph = graph,
        no_factorio_api = true
    }
end

return M
