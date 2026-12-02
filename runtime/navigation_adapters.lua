local logger = require("algorithms.logger")

local M = {}

M.MAX_REGION_CELLS = 400
M.CELL_SIZE = 1
M.DEFAULT_PROTOTYPE_NAME = "character"

local function is_finite_number(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function validate_integer(value, name)
    logger.write("runtime.navigation_adapters.validate_integer", "validando " .. name)
    if type(value) ~= "number" or value % 1 ~= 0 then
        logger.fail(
            "runtime.navigation_adapters.validate_integer",
            name .. " deve ser um inteiro",
            3
        )
    end
    logger.write("runtime.navigation_adapters.validate_integer", "resultado valido")
    return value
end

local function validate_origin(origin)
    logger.write("runtime.navigation_adapters.validate_origin", "validando origem")
    if type(origin) ~= "table"
        or not is_finite_number(origin.x)
        or not is_finite_number(origin.y) then
        logger.fail(
            "runtime.navigation_adapters.validate_origin",
            "origin deve ser uma tabela com coordenadas x e y finitas",
            3
        )
    end
    logger.write("runtime.navigation_adapters.validate_origin", "origem valida")
    return origin.x, origin.y
end

function M.world_to_cell(origin, world_position)
    logger.write("runtime.navigation_adapters.world_to_cell", "iniciando conversao")
    local origin_x, origin_y = validate_origin(origin)
    if type(world_position) ~= "table"
        or not is_finite_number(world_position.x)
        or not is_finite_number(world_position.y) then
        logger.write("runtime.navigation_adapters.world_to_cell", "resultado: invalid_coordinates")
        return nil, "invalid_coordinates"
    end

    local column = math.floor((world_position.x - origin_x) / M.CELL_SIZE) + 1
    local row = math.floor((world_position.y - origin_y) / M.CELL_SIZE) + 1
    logger.write("runtime.navigation_adapters.world_to_cell", "resultado convertido")
    return {row = row, column = column}
end

function M.cell_to_world(origin, row, column)
    logger.write("runtime.navigation_adapters.cell_to_world", "iniciando conversao")
    local origin_x, origin_y = validate_origin(origin)
    row = validate_integer(row, "row")
    column = validate_integer(column, "column")
    if row < 1 or column < 1 then
        logger.fail(
            "runtime.navigation_adapters.cell_to_world",
            "indices de celula devem ser positivos",
            3
        )
    end

    local position = {
        x = origin_x + (column - 1) * M.CELL_SIZE + M.CELL_SIZE / 2,
        y = origin_y + (row - 1) * M.CELL_SIZE + M.CELL_SIZE / 2
    }
    logger.write("runtime.navigation_adapters.cell_to_world", "resultado convertido")
    return position
end

function M.grid_to_graph(grid)
    logger.write("runtime.navigation_adapters.grid_to_graph", "iniciando conversao")
    if type(grid) ~= "table" or #grid == 0 then
        logger.fail(
            "runtime.navigation_adapters.grid_to_graph",
            "grid deve conter pelo menos uma linha",
            3
        )
    end

    local row_count = #grid
    local column_count
    for row_index = 1, row_count do
        if type(grid[row_index]) ~= "table" or #grid[row_index] == 0 then
            logger.fail(
                "runtime.navigation_adapters.grid_to_graph",
                "linhas do grid devem ser tabelas nao vazias",
                3
            )
        end
        if column_count == nil then
            column_count = #grid[row_index]
        elseif #grid[row_index] ~= column_count then
            logger.fail(
                "runtime.navigation_adapters.grid_to_graph",
                "grid deve ser retangular",
                3
            )
        end
        for column_index = 1, column_count do
            if grid[row_index][column_index] ~= 0 and grid[row_index][column_index] ~= 1 then
                logger.fail(
                    "runtime.navigation_adapters.grid_to_graph",
                    "celulas do grid devem ser 0 ou 1",
                    3
                )
            end
        end
    end

    local cell_to_vertex = {}
    local vertex_to_cell = {}
    local next_vertex = 1
    for row_index = 1, row_count do
        cell_to_vertex[row_index] = {}
        for column_index = 1, column_count do
            if grid[row_index][column_index] == 0 then
                cell_to_vertex[row_index][column_index] = next_vertex
                vertex_to_cell[next_vertex] = {row = row_index, column = column_index}
                next_vertex = next_vertex + 1
            else
                cell_to_vertex[row_index][column_index] = nil
            end
        end
    end

    local vertex_count = next_vertex - 1
    local weights = {}
    for vertex = 1, vertex_count do
        weights[vertex] = {}
        for neighbor = 1, vertex_count do
            weights[vertex][neighbor] = 0
        end
    end

    for row_index = 1, row_count do
        for column_index = 1, column_count do
            local vertex = cell_to_vertex[row_index][column_index]
            if vertex ~= nil then
                local neighbors = {
                    {row = row_index - 1, column = column_index},
                    {row = row_index, column = column_index - 1},
                    {row = row_index, column = column_index + 1},
                    {row = row_index + 1, column = column_index}
                }
                for _, neighbor_position in ipairs(neighbors) do
                    if neighbor_position.row >= 1
                        and neighbor_position.row <= row_count
                        and neighbor_position.column >= 1
                        and neighbor_position.column <= column_count then
                        local neighbor_vertex = cell_to_vertex
                            [neighbor_position.row][neighbor_position.column]
                        if neighbor_vertex ~= nil then
                            weights[vertex][neighbor_vertex] = 1
                        end
                    end
                end
            end
        end
    end

    logger.write(
        "runtime.navigation_adapters.grid_to_graph",
        "conversao concluida: vertices=" .. vertex_count
    )
    return {
        weights = weights,
        cell_to_vertex = cell_to_vertex,
        vertex_to_cell = vertex_to_cell,
        vertex_count = vertex_count
    }
end

local function validate_region(origin, width, height)
    logger.write("runtime.navigation_adapters.validate_region", "validando dimensoes")
    validate_origin(origin)
    width = validate_integer(width, "width")
    height = validate_integer(height, "height")

    if width < 1 or height < 1 then
        logger.fail(
            "runtime.navigation_adapters.validate_region",
            "width e height devem ser positivos",
            3
        )
    end
    if width * height > M.MAX_REGION_CELLS then
        logger.write("runtime.navigation_adapters.validate_region", "resultado: region_too_large")
        return nil, "region_too_large"
    end

    logger.write("runtime.navigation_adapters.validate_region", "regiao valida")
    return true
end

local function prototype_exists(game_api, prototype_name)
    logger.write("runtime.navigation_adapters.prototype_exists", "validando prototipo")
    if type(game_api) ~= "table"
        or type(game_api.entity_prototypes) ~= "table"
        or not game_api.entity_prototypes[prototype_name] then
        logger.write("runtime.navigation_adapters.prototype_exists", "resultado: unknown_prototype")
        return false
    end
    logger.write("runtime.navigation_adapters.prototype_exists", "prototipo valido")
    return true
end

local function is_cell_walkable(surface, position, prototype_name)
    if type(surface.can_place_entity) == "function" then
        return surface.can_place_entity({
            name = prototype_name,
            position = position
        }) == true
    end

    if type(surface.get_tile) == "function" then
        local tile = surface.get_tile(position.x, position.y)
        if type(tile) == "table" and tile.collidable == false then
            return true
        elseif type(tile) == "table" then
            return tile.collidable ~= true
        end
    end

    return false
end

function M.sample_world(surface, game_api, options)
    logger.write("runtime.navigation_adapters.sample_world", "iniciando amostragem")
    options = type(options) == "table" and options or {}
    local origin = options.origin
    local width = options.width
    local height = options.height
    local start_world = options.start
    local goal_world = options.goal
    local prototype_name = options.prototype_name or M.DEFAULT_PROTOTYPE_NAME

    local valid, region_status = validate_region(origin, width, height)
    if not valid then
        logger.write("runtime.navigation_adapters.sample_world", "resultado: " .. region_status)
        return nil, region_status
    end

    if type(surface) ~= "table" then
        logger.fail(
            "runtime.navigation_adapters.sample_world",
            "surface deve ser fornecida",
            3
        )
    end
    if type(game_api) == "table" and not prototype_exists(game_api, prototype_name) then
        logger.write("runtime.navigation_adapters.sample_world", "resultado: unknown_prototype")
        return nil, "unknown_prototype"
    end

    local start, start_status = M.world_to_cell(origin, start_world)
    if not start then
        logger.write("runtime.navigation_adapters.sample_world", "resultado: " .. start_status)
        return nil, start_status
    end
    local goal, goal_status = M.world_to_cell(origin, goal_world)
    if not goal then
        logger.write("runtime.navigation_adapters.sample_world", "resultado: " .. goal_status)
        return nil, goal_status
    end

    if start.row < 1 or start.row > height
        or start.column < 1 or start.column > width
        or goal.row < 1 or goal.row > height
        or goal.column < 1 or goal.column > width then
        logger.write("runtime.navigation_adapters.sample_world", "resultado: region_out_of_bounds")
        return nil, "region_out_of_bounds"
    end

    local grid = {}
    for row = 1, height do
        grid[row] = {}
        for column = 1, width do
            local center = M.cell_to_world(origin, row, column)
            grid[row][column] = is_cell_walkable(surface, center, prototype_name) and 0 or 1
        end
    end

    local walkable = 0
    for row = 1, height do
        for column = 1, width do
            if grid[row][column] == 0 then
                walkable = walkable + 1
            end
        end
    end
    if walkable == 0 then
        logger.write("runtime.navigation_adapters.sample_world", "resultado: no_walkable_cells")
        return nil, "no_walkable_cells"
    end

    if grid[start.row][start.column] == 1 or grid[goal.row][goal.column] == 1 then
        logger.write("runtime.navigation_adapters.sample_world", "resultado: invalid_endpoint")
        return nil, "invalid_endpoint"
    end

    local graph = M.grid_to_graph(grid)
    logger.write(
        "runtime.navigation_adapters.sample_world",
        "amostragem concluida: celulas=" .. (width * height)
    )
    return {
        grid = grid,
        origin = {x = origin.x, y = origin.y},
        width = width,
        height = height,
        start = start,
        goal = goal,
        graph = graph
    }
end

return M
