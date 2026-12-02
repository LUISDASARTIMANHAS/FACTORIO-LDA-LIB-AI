local logger = require("algorithms.logger")
local M = {}

local NEIGHBORS = {
    {-1, 0},
    {1, 0},
    {0, -1},
    {0, 1}
}

local function validate_grid(grid)
    logger.write("astar.validate_grid", "validating grid")

    if type(grid) ~= "table" then
        logger.fail("astar.validate_grid", "grid must be a table", 3)
    end

    local row_count = #grid
    if row_count == 0 then
        logger.fail("astar.validate_grid", "grid must contain at least one row", 3)
    end

    local grid_count = 0
    local grid_maximum = 0
    for row_index in pairs(grid) do
        if type(row_index) ~= "number" or row_index < 1 or row_index % 1 ~= 0 then
            logger.fail("astar.validate_grid", "grid must use positive integer row indices", 3)
        end

        grid_count = grid_count + 1
        if row_index > grid_maximum then
            grid_maximum = row_index
        end
    end

    if grid_count ~= row_count or grid_maximum ~= row_count then
        logger.fail("astar.validate_grid", "grid rows must be contiguous", 3)
    end

    local column_count
    for row_index = 1, row_count do
        local row = grid[row_index]
        if type(row) ~= "table" then
            logger.fail("astar.validate_grid", "each grid row must be a table", 3)
        end

        local row_count_actual = #row
        if row_count_actual == 0 then
            logger.fail("astar.validate_grid", "grid rows must contain at least one cell", 3)
        end

        local cell_count = 0
        local cell_maximum = 0
        for column_index in pairs(row) do
            if type(column_index) ~= "number"
                or column_index < 1
                or column_index % 1 ~= 0 then
                logger.fail("astar.validate_grid", "grid rows must use positive integer indices", 3)
            end

            cell_count = cell_count + 1
            if column_index > cell_maximum then
                cell_maximum = column_index
            end
        end

        if cell_count ~= row_count_actual or cell_maximum ~= row_count_actual then
            logger.fail("astar.validate_grid", "grid cells must be contiguous", 3)
        end

        if column_count ~= nil and row_count_actual ~= column_count then
            logger.fail("astar.validate_grid", "grid must be rectangular", 3)
        end

        column_count = row_count_actual
        for column_index = 1, column_count do
            local cell = row[column_index]
            if cell ~= 0 and cell ~= 1 then
                logger.fail("astar.validate_grid", "grid cells must be 0 (free) or 1 (blocked)", 3)
            end
        end
    end

    logger.write(
        "astar.validate_grid",
        "validated grid with " .. row_count .. " rows and " .. column_count .. " columns"
    )
    return row_count, column_count
end

local function validate_position(position, name)
    logger.write("astar.validate_position", "validating " .. name)

    if type(position) ~= "table" then
        logger.fail("astar.validate_position", name .. " must be a coordinate table", 3)
    end

    local row = position.row
    local column = position.column
    if type(row) ~= "number" or row % 1 ~= 0
        or type(column) ~= "number" or column % 1 ~= 0 then
        logger.fail(
            "astar.validate_position",
            name .. ".row and " .. name .. ".column must be integers",
            3
        )
    end

    logger.write("astar.validate_position", name .. " is valid")
    return row, column
end

local function create_grid(row_count, column_count, value)
    logger.write("astar.create_grid", "allocating search state")

    local grid = {}
    for row = 1, row_count do
        grid[row] = {}
        for column = 1, column_count do
            grid[row][column] = value
        end
    end

    logger.write("astar.create_grid", "allocated search state")
    return grid
end

local function validate_capture_options(options)
    logger.write("astar.validate_capture_options", "validating capture options")
    if options == nil then
        logger.write("astar.validate_capture_options", "capture disabled")
        return false
    end
    if type(options) ~= "table" then
        logger.fail("astar.validate_capture_options", "options must be a table", 3)
    end
    if options.capture ~= nil and type(options.capture) ~= "boolean" then
        logger.fail("astar.validate_capture_options", "options.capture must be a boolean", 3)
    end
    local capture = options.capture == true
    logger.write("astar.validate_capture_options", "capture " .. (capture and "enabled" or "disabled"))
    return capture
end

local function reconstruct_path(parent_rows, parent_columns, start_row, start_column, goal_row, goal_column, limit)
    logger.write("astar.reconstruct_path", "reconstructing path")

    local reversed_path = {}
    local row = goal_row
    local column = goal_column

    for _ = 1, limit do
        reversed_path[#reversed_path + 1] = {row = row, column = column}
        if row == start_row and column == start_column then
            local path = {}
            for index = #reversed_path, 1, -1 do
                path[#path + 1] = reversed_path[index]
            end
            logger.write("astar.reconstruct_path", "reconstructed " .. #path .. " cells")
            return path
        end

        local parent_row = parent_rows[row][column]
        local parent_column = parent_columns[row][column]
        if parent_row == nil or parent_column == nil then
            logger.write("astar.reconstruct_path", "predecessor chain does not reach the start")
            return nil
        end
        row = parent_row
        column = parent_column
    end

    logger.write("astar.reconstruct_path", "predecessor chain exceeded the grid size")
    return nil
end

function M.find_path(grid, start, goal, options)
    logger.write("astar.find_path", "started")

    local row_count, column_count = validate_grid(grid)
    local start_row, start_column = validate_position(start, "start")
    local goal_row, goal_column = validate_position(goal, "goal")
    local capture = validate_capture_options(options)
    local trace
    if capture then
        trace = {}
    end

    if start_row < 1 or start_row > row_count
        or start_column < 1 or start_column > column_count
        or goal_row < 1 or goal_row > row_count
        or goal_column < 1 or goal_column > column_count
        or grid[start_row][start_column] == 1
        or grid[goal_row][goal_column] == 1 then
        logger.write("astar.find_path", "completed: invalid_endpoint")
        return nil, "invalid_endpoint"
    end

    local g_score = create_grid(row_count, column_count, math.huge)
    local f_score = create_grid(row_count, column_count, math.huge)
    local opened = create_grid(row_count, column_count, false)
    local closed = create_grid(row_count, column_count, false)
    local parent_rows = create_grid(row_count, column_count, nil)
    local parent_columns = create_grid(row_count, column_count, nil)

    g_score[start_row][start_column] = 0
    f_score[start_row][start_column] = math.abs(start_row - goal_row)
        + math.abs(start_column - goal_column)
    opened[start_row][start_column] = true

    local expanded = 0
    while true do
        local current_row
        local current_column
        local current_f
        local current_h

        for row = 1, row_count do
            for column = 1, column_count do
                if opened[row][column] and not closed[row][column] then
                    local heuristic = math.abs(row - goal_row) + math.abs(column - goal_column)
                    if current_row == nil
                        or f_score[row][column] < current_f
                        or (f_score[row][column] == current_f and heuristic < current_h)
                        or (f_score[row][column] == current_f
                            and heuristic == current_h
                            and (row < current_row
                                or (row == current_row and column < current_column))) then
                        current_row = row
                        current_column = column
                        current_f = f_score[row][column]
                        current_h = heuristic
                    end
                end
            end
        end

        if current_row == nil then
            logger.write("astar.find_path", "completed: no_path")
            return nil, "no_path"
        end

        opened[current_row][current_column] = false
        closed[current_row][current_column] = true
        expanded = expanded + 1
        if capture then
            trace[#trace + 1] = {row = current_row, column = current_column}
        end

        if current_row == goal_row and current_column == goal_column then
            local path = reconstruct_path(
                parent_rows,
                parent_columns,
                start_row,
                start_column,
                goal_row,
                goal_column,
                row_count * column_count
            )
            if path == nil then
                logger.fail("astar.find_path", "failed to reconstruct path", 2)
            end

            logger.write(
                "astar.find_path",
                "completed: cost=" .. g_score[goal_row][goal_column] .. ", expanded=" .. expanded
            )
            local result = {
                path = path,
                cost = g_score[goal_row][goal_column],
                expanded = expanded
            }
            if capture then
                result.trace = trace
            end
            return result
        end

        for index = 1, #NEIGHBORS do
            local neighbor_row = current_row + NEIGHBORS[index][1]
            local neighbor_column = current_column + NEIGHBORS[index][2]

            if neighbor_row >= 1 and neighbor_row <= row_count
                and neighbor_column >= 1 and neighbor_column <= column_count
                and grid[neighbor_row][neighbor_column] == 0
                and not closed[neighbor_row][neighbor_column] then
                local tentative_g = g_score[current_row][current_column] + 1
                if not opened[neighbor_row][neighbor_column]
                    or tentative_g < g_score[neighbor_row][neighbor_column] then
                    parent_rows[neighbor_row][neighbor_column] = current_row
                    parent_columns[neighbor_row][neighbor_column] = current_column
                    g_score[neighbor_row][neighbor_column] = tentative_g
                    f_score[neighbor_row][neighbor_column] = tentative_g
                        + math.abs(neighbor_row - goal_row)
                        + math.abs(neighbor_column - goal_column)
                    opened[neighbor_row][neighbor_column] = true
                end
            end
        end
    end
end

return M
