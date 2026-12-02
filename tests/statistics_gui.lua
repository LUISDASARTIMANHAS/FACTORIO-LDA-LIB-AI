package.path = "./?.lua;./?/init.lua;" .. package.path

storage = {}
log = function()
end

local function new_element(parent, definition)
    log("tests.statistics_gui.new_element: started")
    local element = {
        type = definition.type,
        name = definition.name,
        caption = definition.caption,
        children = {},
        valid = true
    }

    element.add = function(child_definition)
        log("tests.statistics_gui.mock_add: started")
        local child = new_element(element, child_definition)
        if child.name then
            element.children[child.name] = child
        end
        log("tests.statistics_gui.mock_add: completed")
        return child
    end
    element.destroy = function()
        log("tests.statistics_gui.mock_destroy: started")
        element.valid = false
        if parent and element.name then
            parent.children[element.name] = nil
        end
        log("tests.statistics_gui.mock_destroy: completed")
    end
    element.force_auto_center = function()
        log("tests.statistics_gui.mock_force_auto_center: started")
        element.centered = true
        log("tests.statistics_gui.mock_force_auto_center: completed")
    end

    log("tests.statistics_gui.new_element: completed")
    return setmetatable(element, {
        __index = function(self, key)
            return self.children[key]
        end
    })
end

local player = {
    index = 1,
    valid = true,
    gui = {
        top = new_element(nil, {type = "flow"}),
        screen = new_element(nil, {type = "flow"})
    }
}

game = {
    connected_players = {player},
    get_player = function(index)
        if index == player.index then
            return player
        end
    end
}

local statistics = require("runtime.statistics")
local statistics_gui = require("runtime.statistics_gui")

statistics.increment("navigation.astar.calls")
statistics_gui.ensure_buttons({player})
local button = player.gui.top.lda_ai_statistics_toggle
assert(button ~= nil)

statistics_gui.on_gui_click({
    element = button,
    player_index = player.index
})

local frame = player.gui.screen.lda_ai_statistics_frame
assert(frame ~= nil and frame.centered)

local metric_table = frame.lda_ai_statistics_body
    .lda_ai_statistics_scroll_pane
    .lda_ai_statistics_table
local metric_name = "lda_ai_statistics_value_navigation.astar.calls"
assert(metric_table[metric_name].caption == "1")

statistics.increment("navigation.astar.calls")
statistics_gui.on_gui_click({
    element = frame.lda_ai_statistics_header.lda_ai_statistics_refresh,
    player_index = player.index
})
assert(metric_table[metric_name].caption == "2")

statistics.increment("agents.created")
statistics_gui.on_gui_click({
    element = frame.lda_ai_statistics_header.lda_ai_statistics_refresh,
    player_index = player.index
})
frame = player.gui.screen.lda_ai_statistics_frame
metric_table = frame.lda_ai_statistics_body
    .lda_ai_statistics_scroll_pane
    .lda_ai_statistics_table
assert(metric_table["lda_ai_statistics_value_agents.created"].caption == "1")

statistics_gui.on_gui_click({
    element = frame.lda_ai_statistics_header.lda_ai_statistics_close,
    player_index = player.index
})
assert(player.gui.screen.lda_ai_statistics_frame == nil)
