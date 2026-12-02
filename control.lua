local statistics_gui = require("runtime.statistics_gui")
local navigation_demo = require("runtime.navigation_demo")
local logger = require("algorithms.logger")

local function add_button_to_all_players()
    logger.write("control.add_button_to_all_players", "started")
    statistics_gui.ensure_buttons(game.players)
    logger.write("control.add_button_to_all_players", "completed")
end

local function on_player_created(event)
    logger.write("control.on_player_created", "started")
    statistics_gui.ensure_buttons({game.get_player(event.player_index)})
    logger.write("control.on_player_created", "completed")
end

script.on_init(add_button_to_all_players)
script.on_configuration_changed(add_button_to_all_players)
script.on_event(defines.events.on_player_created, on_player_created)
script.on_event(defines.events.on_gui_click, statistics_gui.on_gui_click)
navigation_demo.register()