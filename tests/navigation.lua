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
assert(shortest_path.trace == nil)

local traced_shortest = navigation.dijkstra.find_shortest_path(weights, 1, 5, {capture = true})
assert(table.concat(traced_shortest.trace, ",") == "1,2,3,6,4,5")
assert(#traced_shortest.trace == 6)
assert(traced_shortest.trace[#traced_shortest.trace] == 5)

local traced_missing = navigation.dijkstra.find_shortest_path(
    {{0, 0}, {0, 0}},
    1,
    2,
    {capture = true}
)
assert(traced_missing == nil)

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
assert(route.trace == nil)

local traced_route = navigation.astar.find_path(
    grid,
    {row = 1, column = 1},
    {row = 3, column = 4},
    {capture = true}
)
assert(#traced_route.trace == traced_route.expanded)
assert(traced_route.trace[1].row == 1 and traced_route.trace[1].column == 1)
assert(traced_route.trace[#traced_route.trace].row == 3
    and traced_route.trace[#traced_route.trace].column == 4)

local repeat_trace = navigation.astar.find_path(
    grid,
    {row = 1, column = 1},
    {row = 3, column = 4},
    {capture = true}
)
assert(#repeat_trace.trace == #traced_route.trace)
for index = 1, #traced_route.trace do
    assert(traced_route.trace[index].row == repeat_trace.trace[index].row)
    assert(traced_route.trace[index].column == repeat_trace.trace[index].column)
end

local trivial_trace = navigation.astar.find_path(
    {{0}},
    {row = 1, column = 1},
    {row = 1, column = 1},
    {capture = true}
)
assert(trivial_trace.cost == 0)
assert(#trivial_trace.trace == 1)
assert(trivial_trace.trace[1].row == 1 and trivial_trace.trace[1].column == 1)

local trivial_dijkstra = navigation.dijkstra.find_shortest_path(
    {{0}},
    1,
    1,
    {capture = true}
)
assert(trivial_dijkstra.cost == 0)
assert(#trivial_dijkstra.trace == 1)
assert(trivial_dijkstra.trace[1] == 1)

local captured_no_path, captured_no_path_status = navigation.astar.find_path(
    {{0, 1, 0}},
    {row = 1, column = 1},
    {row = 1, column = 3},
    {capture = true}
)
assert(captured_no_path == nil and captured_no_path_status == "no_path")

assert(not pcall(
    navigation.dijkstra.find_shortest_path,
    {{0, 0}, {0, 0}},
    3,
    1,
    {capture = true}
))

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
