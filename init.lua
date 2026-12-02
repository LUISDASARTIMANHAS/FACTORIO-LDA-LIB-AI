local statistics = require("runtime.statistics")
local logger = require("algorithms.logger")
local dijkstra = require("algorithms.navigation.dijkstra")
local astar = require("algorithms.navigation.astar")

local function track_navigation(module, name, method)
    logger.write("init.track_navigation", "started: " .. name .. "." .. method)
    local original = module[method]
    local metric_prefix = "navigation." .. name .. "."

    module[method] = function(...)
        local scope = "init.navigation." .. name .. "." .. method
        logger.write(scope, "started")
        statistics.increment(metric_prefix .. "calls")

        local result, status = original(...)
        if result then
            statistics.increment(metric_prefix .. "paths_found")
            statistics.increment(metric_prefix .. "path_cost_total", result.cost)
            statistics.increment(metric_prefix .. "path_vertices_total", #result.path)
            if result.expanded then
                statistics.increment(metric_prefix .. "expanded_cells_total", result.expanded)
            end
        elseif status then
            statistics.increment(metric_prefix .. status)
        end

        logger.write(scope, "completed: " .. (status or "path_found"))
        return result, status
    end

    logger.write("init.track_navigation", "completed: " .. name .. "." .. method)
end

track_navigation(dijkstra, "dijkstra", "find_shortest_path")
track_navigation(astar, "astar", "find_path")

return {
    navigation = {
        dijkstra = dijkstra,
        astar = astar
    },
    statistics = {
        increment = statistics.increment
    }
}
