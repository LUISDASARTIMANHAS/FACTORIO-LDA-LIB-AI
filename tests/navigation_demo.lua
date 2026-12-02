package.path = "./?.lua;./?/init.lua;" .. package.path

local emitted_logs = {}
log = function(message)
    emitted_logs[#emitted_logs + 1] = message
end

storage = {}

local nth_tick_handler
local registered_events = {}

defines = {
    events = {
        on_player_removed = 1,
        on_entity_destroyed = 2
    }
}

script = {
    on_nth_tick = function(interval, handler)
        nth_tick_handler = handler
    end,
    on_event = function(event_id, handler)
        registered_events[event_id] = handler
    end
}

local rendered_objects = {}
rendering = {
    draw_circle = function()
        local object = {
            valid = true,
        }
        object.destroy = function()
            object.valid = false
        end
        rendered_objects[#rendered_objects + 1] = object
        return object
    end,
    draw_line = function()
        local object = {
            valid = true,
        }
        object.destroy = function()
            object.valid = false
        end
        rendered_objects[#rendered_objects + 1] = object
        return object
    end
}

commands = {
    add_command = function() end
}

local marker_index = 0
local player = {
    valid = true,
    position = {x = 0.5, y = 0.5},
    selected = nil,
    surface = nil,
    print = function() end
}

player.surface = {
    can_place_entity = function()
        return true
    end,
    create_entity = function(request)
        marker_index = marker_index + 1
        local marker = {
            valid = true,
            name = "lda-ai-navigation-marker",
            position = request.position
        }
        marker.teleport = function(position)
            marker.position = position
            return true
        end
        marker.destroy = function()
            marker.valid = false
        end
        return marker
    end
}

game = {
    entity_prototypes = {
        character = {}
    },
    get_player = function(player_index)
        if player_index == 1 then
            return player
        end
        return nil
    end
}

local demo = require("runtime.navigation_demo")

assert(demo.start(1, "grade", "astar") == true)
assert(storage.lda_ai_navigation_demos[1] ~= nil)
assert(nth_tick_handler == demo.on_tick)

local first_state = storage.lda_ai_navigation_demos[1]
assert(first_state.scenario == "grade")
assert(first_state.algorithm == "astar")
assert(first_state.marker.valid)
assert(#first_state.path_positions >= 2)

for _ = 1, #first_state.path_positions + 2 do
    demo.on_tick()
end
assert(storage.lda_ai_navigation_demos[1] == nil)
assert(nth_tick_handler == nil)

assert(demo.start(1, "grade", "dijkstra") == true)
local dijkstra_state = storage.lda_ai_navigation_demos[1]
assert(dijkstra_state.algorithm == "dijkstra")
assert(dijkstra_state.cost >= 0)
demo.cancel(1)
assert(storage.lda_ai_navigation_demos[1] == nil)
assert(nth_tick_handler == nil)

assert(demo.start(1, "invalid", "astar") == false)
assert(demo.start(1, "grade", "invalid") == false)

player.selected = {
    valid = true,
    position = {x = 3.5, y = 3.5}
}
assert(demo.start(1, "mundo", "astar") == true)
demo.cancel(1)

local entity_marker = {
    valid = true,
    name = "lda-ai-navigation-marker"
}
assert(demo.start(1, "grade", "astar") == true)
local entity_state = storage.lda_ai_navigation_demos[1]
entity_marker = entity_state.marker
demo.on_entity_destroyed({entity = entity_marker})
assert(storage.lda_ai_navigation_demos[1] == nil)

demo.on_player_removed({player_index = 1})
demo.register()

local found_log = false
for _, message in ipairs(emitted_logs) do
    if message:find("runtime.navigation_demo", 1, true) then
        found_log = true
        break
    end
end
assert(found_log)
