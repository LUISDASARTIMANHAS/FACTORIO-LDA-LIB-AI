package.path = "./?.lua;./?/init.lua;" .. package.path

local emitted_logs = {}
log = function(message)
    emitted_logs[#emitted_logs + 1] = message
end
storage = {}

local LDA_AI = require("init")
local statistics = require("runtime.statistics")

assert(LDA_AI.statistics.increment("custom.metric"))
assert(LDA_AI.statistics.increment("custom.metric", 2))
assert(statistics.get_snapshot()["custom.metric"] == 3)

local astar_result = LDA_AI.navigation.astar.find_path(
    {{0, 0}, {0, 0}},
    {row = 1, column = 1},
    {row = 2, column = 2}
)
assert(astar_result ~= nil)

local _, dijkstra_status = LDA_AI.navigation.dijkstra.find_shortest_path(
    {{0, 0}, {0, 0}},
    1,
    2
)
assert(dijkstra_status == "no_path")

local snapshot = statistics.get_snapshot()
assert(snapshot["navigation.astar.calls"] == 1)
assert(snapshot["navigation.astar.paths_found"] == 1)
assert(snapshot["navigation.astar.path_cost_total"] == astar_result.cost)
assert(snapshot["navigation.astar.path_vertices_total"] == #astar_result.path)
assert(snapshot["navigation.astar.expanded_cells_total"] == astar_result.expanded)
assert(snapshot["navigation.dijkstra.calls"] == 1)
assert(snapshot["navigation.dijkstra.no_path"] == 1)

snapshot["custom.metric"] = 0
assert(statistics.get_snapshot()["custom.metric"] == 3)
assert(not pcall(LDA_AI.statistics.increment, "invalid metric"))
assert(not pcall(LDA_AI.statistics.increment, "custom.metric", -1))
assert(LDA_AI.statistics.increment("overflow.metric", 1e308))
assert(not pcall(LDA_AI.statistics.increment, "overflow.metric", 1e308))
