local logger = require("algorithms.logger")
local M = {}

local function validate_matrix(weights)
    logger.write("dijkstra.validate_matrix", "validating adjacency matrix")

    if type(weights) ~= "table" then
        logger.fail("dijkstra.validate_matrix", "weights must be a table", 3)
    end

    local size = #weights
    if size == 0 then
        logger.fail("dijkstra.validate_matrix", "weights must contain at least one vertex", 3)
    end

    local count = 0
    local maximum = 0
    for index in pairs(weights) do
        if type(index) ~= "number" or index < 1 or index % 1 ~= 0 then
            logger.fail("dijkstra.validate_matrix", "weights must use positive integer indices", 3)
        end

        count = count + 1
        if index > maximum then
            maximum = index
        end
    end

    if count ~= size or maximum ~= size then
        logger.fail("dijkstra.validate_matrix", "weights must be a dense square matrix", 3)
    end

    for row_index = 1, size do
        local row = weights[row_index]
        if type(row) ~= "table" then
            logger.fail("dijkstra.validate_matrix", "each matrix row must be a table", 3)
        end

        local row_count = 0
        local row_maximum = 0
        for column_index in pairs(row) do
            if type(column_index) ~= "number" or column_index < 1 or column_index % 1 ~= 0 then
                logger.fail("dijkstra.validate_matrix", "matrix rows must use positive integer indices", 3)
            end

            row_count = row_count + 1
            if column_index > row_maximum then
                row_maximum = column_index
            end
        end

        if row_count ~= size or row_maximum ~= size then
            logger.fail("dijkstra.validate_matrix", "weights must be a dense square matrix", 3)
        end

        for column_index = 1, size do
            local weight = row[column_index]
            if type(weight) ~= "number"
                or weight ~= weight
                or weight < 0
                or weight == math.huge then
                logger.fail(
                    "dijkstra.validate_matrix",
                    "edge weights must be finite non-negative numbers",
                    3
                )
            end
        end
    end

    logger.write("dijkstra.validate_matrix", "validated matrix with " .. size .. " vertices")
    return size
end

local function validate_vertex(vertex, size, name)
    logger.write("dijkstra.validate_vertex", "validating " .. name)

    if type(vertex) ~= "number"
        or vertex % 1 ~= 0
        or vertex < 1
        or vertex > size then
        logger.fail(
            "dijkstra.validate_vertex",
            name .. " must be an integer from 1 to " .. size,
            3
        )
    end

    logger.write("dijkstra.validate_vertex", name .. " is valid")
end

local function reconstruct_path(previous, source, destination, size)
    logger.write("dijkstra.reconstruct_path", "reconstructing path")

    local reversed_path = {}
    local current = destination

    for _ = 1, size do
        reversed_path[#reversed_path + 1] = current
        if current == source then
            local path = {}
            for index = #reversed_path, 1, -1 do
                path[#path + 1] = reversed_path[index]
            end
            logger.write("dijkstra.reconstruct_path", "reconstructed " .. #path .. " vertices")
            return path
        end

        current = previous[current]
        if current == nil then
            logger.write("dijkstra.reconstruct_path", "no predecessor chain reaches the source")
            return nil
        end
    end

    logger.write("dijkstra.reconstruct_path", "predecessor chain exceeded the vertex limit")
    return nil
end

local function validate_capture_options(options)
    logger.write("dijkstra.validate_capture_options", "validating capture options")
    if options == nil then
        logger.write("dijkstra.validate_capture_options", "capture disabled")
        return false
    end
    if type(options) ~= "table" then
        logger.fail("dijkstra.validate_capture_options", "options must be a table", 3)
    end
    if options.capture ~= nil and type(options.capture) ~= "boolean" then
        logger.fail("dijkstra.validate_capture_options", "options.capture must be a boolean", 3)
    end
    local capture = options.capture == true
    logger.write("dijkstra.validate_capture_options", "capture " .. (capture and "enabled" or "disabled"))
    return capture
end

function M.find_shortest_path(weights, source, destination, options)
    logger.write("dijkstra.find_shortest_path", "started")

    local size = validate_matrix(weights)
    validate_vertex(source, size, "source")
    validate_vertex(destination, size, "destination")
    local capture = validate_capture_options(options)
    local trace
    if capture then
        trace = {}
    end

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
        if capture then
            trace[#trace + 1] = current
        end
        if current == destination then
            break
        end

        for neighbor = 1, size do
            local weight = weights[current][neighbor]
            if not visited[neighbor] and weight > 0 then
                local candidate = distances[current] + weight
                if candidate == math.huge then
                    logger.fail("dijkstra.find_shortest_path", "path cost exceeds numeric range", 2)
                end

                if candidate < distances[neighbor] then
                    distances[neighbor] = candidate
                    previous[neighbor] = current
                end
            end
        end
    end

    if distances[destination] == math.huge then
        logger.write("dijkstra.find_shortest_path", "completed: no_path")
        return nil, "no_path"
    end

    local path = reconstruct_path(previous, source, destination, size)
    if path == nil then
        logger.fail("dijkstra.find_shortest_path", "failed to reconstruct shortest path", 2)
    end

    local public_distances = {}
    for vertex = 1, size do
        if distances[vertex] < math.huge then
            public_distances[vertex] = distances[vertex]
        end
    end

    logger.write(
        "dijkstra.find_shortest_path",
        "completed: cost=" .. distances[destination] .. ", vertices=" .. #path
    )
    local result = {
        path = path,
        cost = distances[destination],
        distances = public_distances,
        previous = previous
    }
    if capture then
        result.trace = trace
    end
    return result
end

return M
