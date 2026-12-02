local logger = require("algorithms.logger")
local astar = require("algorithms.navigation.astar")
local dijkstra = require("algorithms.navigation.dijkstra")
local adapters = require("runtime.navigation_adapters")
local fixture = require("runtime.navigation_fixture")

local M = {}

local STORAGE_KEY = "lda_ai_navigation_demos"
local MARKER_NAME = "lda-ai-navigation-marker"
local STEP_INTERVAL = 30
local WORLD_WIDTH = 20
local WORLD_HEIGHT = 20

local function write(scope, message)
    logger.write("runtime.navigation_demo." .. scope, message)
end

local function get_demos()
    write("get_demos", "started")
    if type(storage) ~= "table" then
        logger.fail("runtime.navigation_demo.get_demos", "Factorio storage is unavailable", 3)
    end
    local demos = storage[STORAGE_KEY]
    if demos == nil then
        demos = {}
        storage[STORAGE_KEY] = demos
    elseif type(demos) ~= "table" then
        logger.fail("runtime.navigation_demo.get_demos", "navigation demo storage must be a table", 2)
    end
    write("get_demos", "completed")
    return demos
end

local function print_player(player, message)
    if player and type(player.print) == "function" then
        player.print(message)
    end
    write("print_player", "mensagem enviada")
end

local function is_valid(value)
    return value ~= nil and value.valid == true
end

local function sorted_player_indices(demos)
    local indices = {}
    for player_index in pairs(demos) do
        indices[#indices + 1] = player_index
    end
    table.sort(indices)
    return indices
end

local function destroy_renderings(demo)
    if type(demo.renderings) ~= "table" then
        return
    end
    for _, render_object in ipairs(demo.renderings) do
        if is_valid(render_object) and type(render_object.destroy) == "function" then
            render_object.destroy()
        end
    end
    demo.renderings = {}
end

local function destroy_marker(demo)
    if is_valid(demo.marker) and type(demo.marker.destroy) == "function" then
        demo.marker.destroy()
    end
    demo.marker = nil
end

local function update_tick_handler(demos)
    write("update_tick_handler", "started")
    local active = false
    for _, player_index in ipairs(sorted_player_indices(demos)) do
        if demos[player_index] ~= nil then
            active = true
            break
        end
    end

    if active then
        script.on_nth_tick(STEP_INTERVAL, M.on_tick)
    else
        script.on_nth_tick(STEP_INTERVAL, nil)
    end
    write("update_tick_handler", "completed: active=" .. tostring(active))
end

local function finish_demo(player_index, message)
    write("finish_demo", "started")
    local demos = get_demos()
    local demo = demos[player_index]
    if demo == nil then
        write("finish_demo", "demo inexistente")
        return
    end

    local player = game.get_player(player_index)
    destroy_marker(demo)
    destroy_renderings(demo)
    demos[player_index] = nil
    update_tick_handler(demos)
    if player then
        print_player(player, message)
    end
    write("finish_demo", "completed")
end

local function draw_circle(surface, player, position, color)
    if type(rendering) ~= "table" or type(rendering.draw_circle) ~= "function" then
        return nil
    end
    local ok, render_object = pcall(rendering.draw_circle, {
        surface = surface,
        target = position,
        radius = 0.16,
        width = 1,
        color = color,
        filled = true,
        players = {player}
    })
    if ok then
        return render_object
    end
    write("draw_circle", "falha ao criar marcador visual")
    return nil
end

local function draw_line(surface, player, from, to)
    if type(rendering) ~= "table" or type(rendering.draw_line) ~= "function" then
        return nil
    end
    local ok, render_object = pcall(rendering.draw_line, {
        surface = surface,
        from = from,
        to = to,
        width = 4,
        color = {r = 0.2, g = 0.8, b = 1.0, a = 0.85},
        players = {player}
    })
    if ok then
        return render_object
    end
    write("draw_line", "falha ao criar linha visual")
    return nil
end

local function add_visualization(demo)
    write("add_visualization", "started")
    demo.renderings = {}

    local surface = demo.surface
    local player = demo.player
    for _, position in ipairs(demo.trace_positions) do
        local render_object = draw_circle(
            surface,
            player,
            position,
            {r = 1.0, g = 0.55, b = 0.1, a = 0.65}
        )
        if is_valid(render_object) then
            demo.renderings[#demo.renderings + 1] = render_object
        end
    end

    for index = 1, #demo.path_positions - 1 do
        local render_object = draw_line(
            surface,
            player,
            demo.path_positions[index],
            demo.path_positions[index + 1]
        )
        if is_valid(render_object) then
            demo.renderings[#demo.renderings + 1] = render_object
        end
    end

    write("add_visualization", "completed: drawings=" .. #demo.renderings)
end

local function normalize_algorithm(value)
    value = type(value) == "string" and value:lower() or ""
    if value == "astar" or value == "a*" or value == "a-star" then
        return "astar"
    elseif value == "dijkstra" then
        return "dijkstra"
    end
    return nil
end

local function normalize_scenario(value)
    value = type(value) == "string" and value:lower() or ""
    if value == "grade" or value == "mundo" then
        return value
    end
    return nil
end

local function format_summary(demo)
    return string.format(
        "[LDA-AI] demo concluida: algoritmo=%s, cenario=%s, custo=%g, caminho=%d, nos visitados=%d",
        demo.algorithm,
        demo.scenario,
        demo.cost,
        demo.path_length,
        demo.expanded
    )
end

local function run_fixed(player, algorithm)
    local sampled = fixture.get_fixture()
    local astar_result
    local dijkstra_result
    if algorithm == "astar" then
        astar_result = astar.find_path(
            sampled.grid,
            sampled.start,
            sampled.goal,
            {capture = true}
        )
        if astar_result then
            return sampled, astar_result.path, astar_result.trace,
                astar_result.cost, astar_result.expanded
        end
    else
        local source = sampled.graph.cell_to_vertex[sampled.start.row][sampled.start.column]
        local destination = sampled.graph.cell_to_vertex[sampled.goal.row][sampled.goal.column]
        dijkstra_result = dijkstra.find_shortest_path(
            sampled.graph.weights,
            source,
            destination,
            {capture = true}
        )
        if dijkstra_result then
            local trace_positions = {}
            for _, vertex in ipairs(dijkstra_result.trace) do
                trace_positions[#trace_positions + 1] =
                    sampled.graph.vertex_to_cell[vertex]
            end
            local path_positions = {}
            for _, vertex in ipairs(dijkstra_result.path) do
                path_positions[#path_positions + 1] =
                    sampled.graph.vertex_to_cell[vertex]
            end
            dijkstra_result.trace = trace_positions
            dijkstra_result.path = path_positions
            return sampled, dijkstra_result.path, dijkstra_result.trace,
                dijkstra_result.cost, #dijkstra_result.trace
        end
    end
    return nil, nil, nil, nil, nil
end

local function world_origin(player)
    return {
        x = math.floor(player.position.x) - 10,
        y = math.floor(player.position.y) - 10
    }
end

local function run_world(player, algorithm)
    if not player or not player.valid or not player.surface then
        return nil, "player_unavailable"
    end
    local selected = player.selected
    if not is_valid(selected) then
        return nil, "selected_entity_missing"
    end

    local origin = world_origin(player)
    local sampled, status = adapters.sample_world(
        player.surface,
        game,
        {
            origin = origin,
            width = WORLD_WIDTH,
            height = WORLD_HEIGHT,
            start = player.position,
            goal = selected.position,
            prototype_name = "character"
        }
    )
    if not sampled then
        return nil, status
    end

    if algorithm == "astar" then
        local result = astar.find_path(
            sampled.grid,
            sampled.start,
            sampled.goal,
            {capture = true}
        )
        if result then
            return sampled, result.path, result.trace, result.cost, result.expanded
        end
        return nil, "no_path"
    end

    local source = sampled.graph.cell_to_vertex[sampled.start.row][sampled.start.column]
    local destination = sampled.graph.cell_to_vertex[sampled.goal.row][sampled.goal.column]
    local result = dijkstra.find_shortest_path(
        sampled.graph.weights,
        source,
        destination,
        {capture = true}
    )
    if not result then
        return nil, "no_path"
    end

    local path = {}
    for _, vertex in ipairs(result.path) do
        path[#path + 1] = sampled.graph.vertex_to_cell[vertex]
    end
    local trace = {}
    for _, vertex in ipairs(result.trace) do
        trace[#trace + 1] = sampled.graph.vertex_to_cell[vertex]
    end
    return sampled, path, trace, result.cost, #trace
end

local function create_marker(surface, position)
    if type(surface.create_entity) ~= "function" then
        return nil
    end
    local ok, marker = pcall(surface.create_entity, {
        name = MARKER_NAME,
        position = position,
        force = "neutral",
        raise_built = false
    })
    if ok and is_valid(marker) then
        return marker
    end
    write("create_marker", "falha ao criar marcador")
    return nil
end

function M.start(player_index, scenario_name, algorithm_name)
    write("start", "started")
    local scenario = normalize_scenario(scenario_name)
    local algorithm = normalize_algorithm(algorithm_name)
    if not scenario or not algorithm then
        write("start", "argumentos invalidos")
        if game and game.get_player then
            local player = game.get_player(player_index)
            if player then
                print_player(
                    player,
                    "[LDA-AI] Uso: /lda-ai-demo <grade|mundo> <astar|dijkstra>"
                )
            end
        end
        return false
    end

    local player = game and game.get_player and game.get_player(player_index)
    if not player or not player.valid then
        write("start", "completed: player unavailable")
        return false
    end

    M.cancel(player_index)
    local sampled, path, trace, cost, expanded
    if scenario == "grade" then
        sampled, path, trace, cost, expanded = run_fixed(player, algorithm)
    else
        sampled, path, trace, cost, expanded = run_world(player, algorithm)
        if not sampled then
            print_player(player, "[LDA-AI] Demo nao iniciada: " .. tostring(path))
            write("start", "completed: world sample failed")
            return false
        end
    end

    if not sampled or not path then
        print_player(player, "[LDA-AI] Demo nao iniciada: no_path")
        write("start", "completed: no_path")
        return false
    end

    local path_positions = {}
    local trace_positions = {}
    for _, position in ipairs(path) do
        if scenario == "grade" then
            path_positions[#path_positions + 1] =
                adapters.cell_to_world(sampled.origin, position.row, position.column)
        else
            path_positions[#path_positions + 1] =
                adapters.cell_to_world(sampled.origin, position.row, position.column)
        end
    end
    for _, position in ipairs(trace) do
        if scenario == "grade" then
            trace_positions[#trace_positions + 1] =
                adapters.cell_to_world(sampled.origin, position.row, position.column)
        else
            trace_positions[#trace_positions + 1] =
                adapters.cell_to_world(sampled.origin, position.row, position.column)
        end
    end

    local marker = create_marker(player.surface, path_positions[1])
    if not marker then
        print_player(player, "[LDA-AI] Demo nao iniciada: marker_create_failed")
        write("start", "completed: marker_create_failed")
        return false
    end

    local demo = {
        player_index = player_index,
        scenario = scenario,
        algorithm = algorithm,
        marker = marker,
        path_positions = path_positions,
        trace_positions = trace_positions,
        renderings = {},
        step = 1,
        cost = cost,
        path_length = #path_positions,
        expanded = expanded
    }

    add_visualization(demo)
    local demos = get_demos()
    demos[player_index] = demo
    update_tick_handler(demos)

    print_player(player,
        "[LDA-AI] demo iniciada: algoritmo=" .. algorithm
        .. ", cenario=" .. scenario
        .. ", custo=" .. tostring(cost)
        .. ", caminho=" .. #path_positions
        .. ", nos visitados=" .. tostring(expanded))
    write("start", "completed: active demo")
    return true
end

function M.cancel(player_index)
    write("cancel", "started")
    local demos = get_demos()
    local demo = demos[player_index]
    if demo then
        destroy_marker(demo)
        destroy_renderings(demo)
        demos[player_index] = nil
        update_tick_handler(demos)
        local player = game.get_player(player_index)
        if player then
            print_player(player, "[LDA-AI] demo cancelada")
        end
    end
    write("cancel", "completed")
end

function M.on_tick()
    write("on_tick", "started")
    local demos = get_demos()
    local indices = sorted_player_indices(demos)
    for _, player_index in ipairs(indices) do
        local demo = demos[player_index]
        if demo then
            local player = game.get_player(player_index)
            if not player or not player.valid then
                finish_demo(player_index, "[LDA-AI] demo encerrada: jogador removido")
            elseif not is_valid(demo.marker) then
                finish_demo(player_index, "[LDA-AI] demo encerrada: marcador destruido")
            else
                demo.step = demo.step + 1
                if demo.step <= #demo.path_positions then
                    local destination = demo.path_positions[demo.step]
                    local teleported = false
                    if type(demo.marker.teleport) == "function" then
                        local ok, result = pcall(demo.marker.teleport, destination)
                        teleported = ok and result ~= false
                    end
                    if not teleported then
                        finish_demo(player_index, "[LDA-AI] demo encerrada: falha no movimento")
                    elseif demo.step == #demo.path_positions then
                        finish_demo(player_index, format_summary(demo))
                    end
                else
                    finish_demo(player_index, format_summary(demo))
                end
            end
        end
    end
    write("on_tick", "completed")
end

function M.on_player_removed(event)
    if type(event.player_index) ~= "number" then
        write("on_player_removed", "indice invalido")
        return
    end
    M.cancel(event.player_index)
end

function M.on_entity_destroyed(event)
    if not event.entity or event.entity.name ~= MARKER_NAME then
        return
    end
    local demos = get_demos()
    for _, player_index in ipairs(sorted_player_indices(demos)) do
        local demo = demos[player_index]
        if demo and demo.marker == event.entity then
            finish_demo(player_index, "[LDA-AI] demo encerrada: marcador destruido")
            break
        end
    end
end

local function on_command(command)
    if type(command.parameter) ~= "string" then
        M.start(command.player_index, nil, nil)
        return
    end
    local parts = {}
    for part in command.parameter:gmatch("%S+") do
        parts[#parts + 1] = part
    end
    if #parts == 1 and parts[1]:lower() == "cancel" then
        M.cancel(command.player_index)
        return
    end
    M.start(command.player_index, parts[1], parts[2])
end

function M.register()
    write("register", "started")
    commands.add_command(
        "lda-ai-demo",
        "Executa /lda-ai-demo <grade|mundo> <astar|dijkstra>, ou /lda-ai-demo cancel",
        on_command
    )
    script.on_event(defines.events.on_player_removed, M.on_player_removed)
    script.on_event(defines.events.on_entity_destroyed, M.on_entity_destroyed)
    write("register", "completed")
end

return M
