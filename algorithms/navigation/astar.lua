local M = {}

local NEIGHBORS = {
    {-1, 0},
    {1, 0},
    {0, -1},
    {0, 1}
}

local function array_length(array, name)
    if type(array) ~= "table" then
        error(name .. " must be a table", 3)
    end

    local count = 0
    local maximum = 0

    for index in pairs(array) do
        if type(index) ~= "number" or index < 1 or index % 1 ~= 0 then
            error(name .. " must use positive integer indices", 3)
        end

        count = count + 1
        if index > maximum then
            maximum = index
        end
    end

    if count ~= maximum then
        error(name .. " must not contain gaps", 3)
    end

    return maximum
end

local function validate_grid(grid)
    local row_count = array_length(grid, "grid")
    if row_count == 0 then
        error("grid must contain at least one row", 3)
    end

    local column_count
    for row = 1, row_count do
        local current_column_count = array_length(grid[row], "grid[" .. row .. "]")
        if current_column_count == 0 then
            error("grid rows must contain at least one cell", 3)
        end
        if column_count ~= nil and current_column_count ~= column_count then
            error("grid must be rectangular", 3)
        end

        column_count = current_column_count
        for column = 1, column_count do
            local cell = grid[row][column]
            if cell ~= 0 and cell ~= 1 then
                error("grid cells must be 0 (free) or 1 (blocked)", 3)
            end
        end
    end

    return row_count, column_count
end

local function validate_position(position, name)
    if type(position) ~= "table" then
        error(name .. " must be a {row, column} table", 3)
    end

    local row = position.row
    local column = position.column
    if type(row) ~= "number" or row % 1 ~= 0
        or type(column) ~= "number" or column % 1 ~= 0 then
        error(name .. ".row and " .. name .. ".column must be integers", 3)
    end

    return row, column
end

local function inside_grid(row, column, row_count, column_count)
    return row >= 1 and row <= row_count
        and column >= 1 and column <= column_count
end

local function manhattan_distance(row, column, goal_row, goal_column)
    return math.abs(row - goal_row) + math.abs(column - goal_column)
end

local function create_grid(row_count, column_count, value)
    local grid = {}
    for row = 1, row_count do
        grid[row] = {}
        for column = 1, column_count do
            grid[row][column] = value
        end
    end
    return grid
end

local function reconstruct_path(parent_rows, parent_columns, start_row, start_column, goal_row, goal_column, limit)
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
            return path
        end

        local parent_row = parent_rows[row][column]
        local parent_column = parent_columns[row][column]
        if parent_row == nil or parent_column == nil then
            return nil
        end
        row = parent_row
        column = parent_column
    end

    return nil
end

function M.find_path(grid, start, goal)
    local row_count, column_count = validate_grid(grid)
    local start_row, start_column = validate_position(start, "start")
    local goal_row, goal_column = validate_position(goal, "goal")

    if not inside_grid(start_row, start_column, row_count, column_count)
        or not inside_grid(goal_row, goal_column, row_count, column_count)
        or grid[start_row][start_column] == 1
        or grid[goal_row][goal_column] == 1 then
        return nil, "invalid_endpoint"
    end

    local g_score = create_grid(row_count, column_count, math.huge)
    local f_score = create_grid(row_count, column_count, math.huge)
    local opened = create_grid(row_count, column_count, false)
    local closed = create_grid(row_count, column_count, false)
    local parent_rows = create_grid(row_count, column_count, nil)
    local parent_columns = create_grid(row_count, column_count, nil)

    g_score[start_row][start_column] = 0
    f_score[start_row][start_column] = manhattan_distance(
        start_row, start_column, goal_row, goal_column
    )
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
                    local heuristic = manhattan_distance(row, column, goal_row, goal_column)
                    if current_row == nil
                        or f_score[row][column] < current_f
                        or (f_score[row][column] == current_f and heuristic < current_h) then
                        current_row = row
                        current_column = column
                        current_f = f_score[row][column]
                        current_h = heuristic
                    end
                end
            end
        end

        if current_row == nil then
            return nil, "no_path"
        end

        opened[current_row][current_column] = false
        closed[current_row][current_column] = true
        expanded = expanded + 1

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
                error("failed to reconstruct the A-star path", 2)
            end

            return {
                path = path,
                cost = g_score[goal_row][goal_column],
                expanded = expanded
            }
        end

        for index = 1, #NEIGHBORS do
            local neighbor_row = current_row + NEIGHBORS[index][1]
            local neighbor_column = current_column + NEIGHBORS[index][2]

            if inside_grid(neighbor_row, neighbor_column, row_count, column_count)
                and grid[neighbor_row][neighbor_column] == 0
                and not closed[neighbor_row][neighbor_column] then
                local tentative_g = g_score[current_row][current_column] + 1
                if not opened[neighbor_row][neighbor_column]
                    or tentative_g < g_score[neighbor_row][neighbor_column] then
                    parent_rows[neighbor_row][neighbor_column] = current_row
                    parent_columns[neighbor_row][neighbor_column] = current_column
                    g_score[neighbor_row][neighbor_column] = tentative_g
                    f_score[neighbor_row][neighbor_column] = tentative_g
                        + manhattan_distance(neighbor_row, neighbor_column, goal_row, goal_column)
                    opened[neighbor_row][neighbor_column] = true
                end
            end
        end
    end
end

return M
