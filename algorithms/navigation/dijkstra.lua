local M = {}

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

local function validate_matrix(weights)
    local size = array_length(weights, "weights")
    if size == 0 then
        error("weights must contain at least one vertex", 3)
    end

    for row_index = 1, size do
        local row_size = array_length(weights[row_index], "weights[" .. row_index .. "]")
        if row_size ~= size then
            error("weights must be a square matrix", 3)
        end

        for column_index = 1, size do
            local weight = weights[row_index][column_index]
            if type(weight) ~= "number"
                or weight ~= weight
                or weight < 0
                or weight == math.huge then
                error("edge weights must be finite non-negative numbers", 3)
            end
        end
    end

    return size
end

local function validate_vertex(vertex, size, name)
    if type(vertex) ~= "number"
        or vertex % 1 ~= 0
        or vertex < 1
        or vertex > size then
        error(name .. " must be an integer from 1 to " .. size, 3)
    end
end

local function reconstruct_path(previous, source, destination, size)
    local reversed_path = {}
    local current = destination

    for _ = 1, size do
        reversed_path[#reversed_path + 1] = current
        if current == source then
            local path = {}
            for index = #reversed_path, 1, -1 do
                path[#path + 1] = reversed_path[index]
            end
            return path
        end

        current = previous[current]
        if current == nil then
            return nil
        end
    end

    return nil
end

function M.find_shortest_path(weights, source, destination)
    local size = validate_matrix(weights)
    validate_vertex(source, size, "source")
    validate_vertex(destination, size, "destination")

    local distances = {}
    local previous = {}
    local visited = {}

    for vertex = 1, size do
        distances[vertex] = math.huge
        visited[vertex] = false
    end
    distances[source] = 0

    for _ = 1, size do
        local current
        for vertex = 1, size do
            if not visited[vertex]
                and distances[vertex] < math.huge
                and (current == nil or distances[vertex] < distances[current]) then
                current = vertex
            end
        end

        if current == nil then
            break
        end

        visited[current] = true
        if current == destination then
            break
        end

        for neighbor = 1, size do
            local weight = weights[current][neighbor]
            if not visited[neighbor] and weight > 0 then
                local candidate = distances[current] + weight
                if candidate == math.huge then
                    error("path cost exceeds the numeric range", 2)
                end

                if candidate < distances[neighbor] then
                    distances[neighbor] = candidate
                    previous[neighbor] = current
                end
            end
        end
    end

    if distances[destination] == math.huge then
        return nil, "no_path"
    end

    local path = reconstruct_path(previous, source, destination, size)
    if path == nil then
        error("failed to reconstruct the shortest path", 2)
    end

    local public_distances = {}
    for vertex = 1, size do
        if distances[vertex] < math.huge then
            public_distances[vertex] = distances[vertex]
        end
    end

    return {
        path = path,
        cost = distances[destination],
        distances = public_distances,
        previous = previous
    }
end

return M
