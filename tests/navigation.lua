package.path = "./?.lua;./?/init.lua;" .. package.path

local emitted_logs = {}
log = function(message)
    emitted_logs[#emitted_logs + 1] = message
end

local navigation = require("init").navigation

local weights = {
    {0, 7, 9, 0, 0, 14},
    {7, 0, 10, 15, 0, 0},
    {9, 10, 0, 11, 0, 2},
    {0, 15, 11, 0, 6, 0},
    {0, 0, 0, 6, 0, 9},
    {14, 0, 2, 0, 9, 0}
}

local shortest_path = navigation.dijkstra.find_shortest_path(weights, 1, 5)
assert(shortest_path.cost == 20)
assert(table.concat(shortest_path.path, ",") == "1,3,6,5")

local missing_path, missing_path_error = navigation.dijkstra.find_shortest_path(
    {{0, 0}, {0, 0}},
    1,
    2
)
assert(missing_path == nil and missing_path_error == "no_path")
assert(not pcall(
    navigation.dijkstra.find_shortest_path,
    {{0, -1}, {-1, 0}},
    1,
    2
))
assert(emitted_logs[#emitted_logs]:find("error:", 1, true) ~= nil)

local grid = {
    {0, 0, 0, 0},
    {1, 1, 0, 1},
    {0, 0, 0, 0}
}

local route = navigation.astar.find_path(
    grid,
    {row = 1, column = 1},
    {row = 3, column = 4}
)
assert(route.cost == 5)
assert(#route.path == 6)
assert(route.path[1].row == 1 and route.path[1].column == 1)
assert(route.path[6].row == 3 and route.path[6].column == 4)

local blocked_path, blocked_error = navigation.astar.find_path(
    grid,
    {row = 2, column = 1},
    {row = 3, column = 4}
)
assert(blocked_path == nil and blocked_error == "invalid_endpoint")

local disconnected_path, disconnected_error = navigation.astar.find_path(
    {{0, 1, 0}},
    {row = 1, column = 1},
    {row = 1, column = 3}
)
assert(disconnected_path == nil and disconnected_error == "no_path")

assert(not pcall(
    navigation.astar.find_path,
    {{0, 0}, {0}},
    {row = 1, column = 1},
    {row = 2, column = 1}
))
assert(emitted_logs[#emitted_logs]:find("error:", 1, true) ~= nil)

local expected_scopes = {
    "dijkstra.validate_matrix",
    "dijkstra.validate_vertex",
    "dijkstra.reconstruct_path",
    "dijkstra.find_shortest_path",
    "astar.validate_grid",
    "astar.validate_position",
    "astar.create_grid",
    "astar.reconstruct_path",
    "astar.find_path"
}

for _, scope in ipairs(expected_scopes) do
    local found = false
    for _, message in ipairs(emitted_logs) do
        if message:find(scope, 1, true) then
            found = true
            break
        end
    end
    assert(found, "missing diagnostic log for " .. scope)
end
