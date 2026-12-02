package.path = "./?.lua;./?/init.lua;" .. package.path

local emitted_logs = {}
log = function(message)
    emitted_logs[#emitted_logs + 1] = message
end

local adapters = require("runtime.navigation_adapters")
local fixture = require("runtime.navigation_fixture")

local blocked = {}
blocked["11.5,10.5"] = true
blocked["13.5,10.5"] = true

local surface = {
    can_place_entity = function(request)
        local key = request.position.x .. "," .. request.position.y
        return not blocked[key]
    end
}

local sampled, status = adapters.sample_world(
    surface,
    nil,
    {
        origin = {x = 10, y = 10},
        width = 4,
        height = 3,
        start = {x = 10.5, y = 10.5},
        goal = {x = 13.5, y = 12.5},
        prototype_name = "character"
    }
)
assert(status == nil)
assert(sampled.grid[1][1] == 0)
assert(sampled.grid[1][2] == 1)
assert(sampled.grid[3][4] == 0)
assert(sampled.start.row == 1 and sampled.start.column == 1)
assert(sampled.start.row == 1 and sampled.start.column == 1)
assert(sampled.graph.vertex_count == 10)
assert(#sampled.graph.weights == sampled.graph.vertex_count)

local graph = sampled.graph
for vertex = 1, graph.vertex_count do
    local row_edges = 0
    local cell = graph.vertex_to_cell[vertex]
    for neighbor = 1, graph.vertex_count do
        local weight = graph.weights[vertex][neighbor]
        assert(weight == 0 or weight == 1)
        if weight == 1 then
            row_edges = row_edges + 1
            local neighbor_cell = graph.vertex_to_cell[neighbor]
            local distance = math.abs(cell.row - neighbor_cell.row)
                + math.abs(cell.column - neighbor_cell.column)
            assert(distance == 1)
        end
    end
    assert(row_edges >= 1)
end

local blocked_endpoint, blocked_status = adapters.sample_world(
    surface,
    nil,
    {
        origin = {x = 10, y = 10},
        width = 4,
        height = 3,
        start = {x = 10.5, y = 10.5},
        goal = {x = 11.5, y = 10.5}
    }
)
assert(blocked_endpoint == nil and blocked_status == "invalid_endpoint")

local out_of_bounds, out_of_bounds_status = adapters.sample_world(
    surface,
    nil,
    {
        origin = {x = 10, y = 10},
        width = 4,
        height = 3,
        start = {x = 9.5, y = 10.5},
        goal = {x = 12.5, y = 12.5}
    }
)
assert(out_of_bounds == nil and out_of_bounds_status == "region_out_of_bounds")

local too_large, too_large_status = adapters.sample_world(
    surface,
    nil,
    {
        origin = {x = 0, y = 0},
        width = 21,
        height = 20,
        start = {x = 0.5, y = 0.5},
        goal = {x = 1.5, y = 1.5}
    }
)
assert(too_large == nil and too_large_status == "region_too_large")

local no_walkable_surface = {
    can_place_entity = function()
        return false
    end
}
local no_walkable, no_walkable_status = adapters.sample_world(
    no_walkable_surface,
    nil,
    {
        origin = {x = 0, y = 0},
        width = 2,
        height = 2,
        start = {x = 0.5, y = 0.5},
        goal = {x = 1.5, y = 1.5}
    }
)
assert(no_walkable == nil and no_walkable_status == "no_walkable_cells")

local fixed_one = fixture.get_fixture()
local fixed_two = fixture.get_fixture()
assert(fixed_one.no_factorio_api == true)
assert(fixed_one.origin.x == 0 and fixed_one.origin.y == 0)
assert(table.concat(fixed_one.grid[1], ",") == "0,0,0,0,0")
assert(fixed_one.graph.vertex_count == fixed_two.graph.vertex_count)
assert(fixed_one.graph.vertex_to_cell[1].row == 1)
assert(fixed_one.graph.vertex_to_cell[1].column == 1)

local found_log = false
for _, message in ipairs(emitted_logs) do
    if message:find("runtime.navigation_adapters.sample_world", 1, true) then
        found_log = true
        break
    end
end
assert(found_log)
