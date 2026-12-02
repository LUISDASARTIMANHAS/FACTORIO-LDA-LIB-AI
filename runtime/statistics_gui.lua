local statistics = require("runtime.statistics")
local logger = require("algorithms.logger")

local M = {}

local BUTTON_NAME = "lda_ai_statistics_toggle"
local FRAME_NAME = "lda_ai_statistics_frame"
local HEADER_NAME = "lda_ai_statistics_header"
local BODY_NAME = "lda_ai_statistics_body"
local SCROLL_PANE_NAME = "lda_ai_statistics_scroll_pane"
local TABLE_NAME = "lda_ai_statistics_table"
local EMPTY_NAME = "lda_ai_statistics_empty"
local REFRESH_NAME = "lda_ai_statistics_refresh"
local CLOSE_NAME = "lda_ai_statistics_close"

local function render_statistics(frame)
    logger.write("runtime.statistics_gui.render_statistics", "started")
    local metrics = statistics.get_snapshot()
    local names = {}

    for name in pairs(metrics) do
        names[#names + 1] = name
    end
    table.sort(names)

    local old_body = frame[BODY_NAME]
    local old_scroll_pane = old_body and old_body[SCROLL_PANE_NAME]
    local existing_table = old_scroll_pane and old_scroll_pane[TABLE_NAME]
    if existing_table then
        local can_update = true
        for _, name in ipairs(names) do
            if not existing_table["lda_ai_statistics_value_" .. name] then
                can_update = false
                break
            end
        end

        if can_update then
            for _, name in ipairs(names) do
                existing_table["lda_ai_statistics_value_" .. name].caption = tostring(metrics[name])
            end
            logger.write(
                "runtime.statistics_gui.render_statistics",
                "completed: metrics=" .. #names
            )
            return
        end
    elseif #names == 0 and old_body and old_body[EMPTY_NAME] then
        logger.write("runtime.statistics_gui.render_statistics", "completed: metrics=0")
        return
    end

    if old_body then
        old_body.destroy()
    end

    local body = frame.add{
        type = "flow",
        name = BODY_NAME,
        direction = "vertical"
    }

    if #names == 0 then
        body.add{
            type = "label",
            name = EMPTY_NAME,
            caption = {"lda-ai-statistics.empty"}
        }
        logger.write("runtime.statistics_gui.render_statistics", "completed: metrics=0")
        return
    end

    local scroll_pane = body.add{
        type = "scroll-pane",
        name = SCROLL_PANE_NAME
    }
    local metric_table = scroll_pane.add{
        type = "table",
        name = TABLE_NAME,
        column_count = 2
    }

    for _, name in ipairs(names) do
        metric_table.add{
            type = "label",
            name = "lda_ai_statistics_name_" .. name,
            caption = name
        }
        metric_table.add{
            type = "label",
            name = "lda_ai_statistics_value_" .. name,
            caption = tostring(metrics[name])
        }
    end

    logger.write("runtime.statistics_gui.render_statistics", "completed: metrics=" .. #names)
end

local function open_frame(player)
    logger.write("runtime.statistics_gui.open_frame", "started")
    local existing_frame = player.gui.screen[FRAME_NAME]
    if existing_frame then
        existing_frame.destroy()
        logger.write("runtime.statistics_gui.open_frame", "completed: frame closed")
        return
    end

    local frame = player.gui.screen.add{
        type = "frame",
        name = FRAME_NAME,
        direction = "vertical",
        caption = {"lda-ai-statistics.title"}
    }
    local header = frame.add{
        type = "flow",
        name = HEADER_NAME,
        direction = "horizontal"
    }
    header.add{
        type = "button",
        name = REFRESH_NAME,
        caption = {"lda-ai-statistics.refresh"}
    }
    header.add{
        type = "button",
        name = CLOSE_NAME,
        caption = {"lda-ai-statistics.close"}
    }

    render_statistics(frame)
    frame.force_auto_center()
    logger.write("runtime.statistics_gui.open_frame", "completed: frame opened")
end

function M.ensure_buttons(players)
    logger.write("runtime.statistics_gui.ensure_buttons", "started")
    local added = 0

    for _, player in pairs(players) do
        if player and player.valid and not player.gui.top[BUTTON_NAME] then
            player.gui.top.add{
                type = "button",
                name = BUTTON_NAME,
                caption = {"lda-ai-statistics.button"}
            }
            added = added + 1
        end
    end

    logger.write("runtime.statistics_gui.ensure_buttons", "completed: added=" .. added)
end

function M.on_gui_click(event)
    local element = event.element
    if not element or not element.valid then
        logger.write("runtime.statistics_gui.on_gui_click", "ignored invalid element")
        return
    end

    local element_name = element.name
    if element_name ~= BUTTON_NAME and element_name ~= REFRESH_NAME and element_name ~= CLOSE_NAME then
        logger.write("runtime.statistics_gui.on_gui_click", "ignored unrelated element")
        return
    end

    logger.write("runtime.statistics_gui.on_gui_click", "started: " .. element_name)
    local player = game.get_player(event.player_index)
    if not player then
        logger.write("runtime.statistics_gui.on_gui_click", "completed: player unavailable")
        return
    end

    if element_name == BUTTON_NAME then
        open_frame(player)
    elseif element_name == REFRESH_NAME then
        local frame = player.gui.screen[FRAME_NAME]
        if frame then
            render_statistics(frame)
        end
    elseif element_name == CLOSE_NAME then
        local frame = player.gui.screen[FRAME_NAME]
        if frame then
            frame.destroy()
        end
    end
    logger.write("runtime.statistics_gui.on_gui_click", "completed: " .. element_name)
end

return M
