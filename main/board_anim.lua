local M = {}

-- Node names that participate in collapse
local COLLAPSE_NODES = {"line_v1", "line_v2", "line_h1", "line_h2"}
for i = 1, 9 do
    table.insert(COLLAPSE_NODES, "cell_" .. i)
end

-- Timing constants
local COLLAPSE_BUMP_DURATION = 0.15
local COLLAPSE_DURATION = 0.4
local STAR_DURATION = 0.5
local STAR_INTERVAL = 0.2
local RESTART_DURATION = 0.3

--- Animate a cell appearing with bounce (called on each move)
function M.play_cell(cell_index, player_tex)
    local node = gui.get_node("cell_" .. cell_index)
    gui.set_texture(node, "main")
    gui.play_flipbook(node, player_tex)
    gui.set_alpha(node, 1.0)
    gui.set_scale(node, vmath.vector3(0, 0, 1))
    gui.animate(node, gui.PROP_SCALE, vmath.vector3(1, 1, 1), gui.EASING_OUTBOUNCE, 0.4)
end

--- Collapse the board: scale up slightly, then down to 0. Calls on_complete when done.
function M.collapse(on_complete)
    -- Fade out status text
    gui.animate(gui.get_node("status_text"), gui.PROP_COLOR, vmath.vector4(0, 0, 0, 0), gui.EASING_LINEAR, COLLAPSE_BUMP_DURATION)

    for idx, name in ipairs(COLLAPSE_NODES) do
        local node = gui.get_node(name)
        gui.animate(node, gui.PROP_SCALE, vmath.vector3(1.05, 1.05, 1), gui.EASING_INQUAD, COLLAPSE_BUMP_DURATION, 0, function()
            local cb = nil
            if idx == #COLLAPSE_NODES and on_complete then
                cb = on_complete
            end
            gui.animate(node, gui.PROP_SCALE, vmath.vector3(0, 0, 1), gui.EASING_INBACK, COLLAPSE_DURATION, 0, cb)
        end)
    end
end

--- Show the result screen: result text, stars, restart button
function M.show_result(result_text, star_count)
    -- Result text fade in
    local result_node = gui.get_node("result_text")
    gui.set_text(result_node, result_text)
    gui.animate(result_node, gui.PROP_COLOR, vmath.vector4(0, 0, 0, 1), gui.EASING_LINEAR, 0.3)

    -- Stars with staggered bounce
    for i = 1, 3 do
        local star = gui.get_node("star_" .. i)
        if i <= star_count then
            gui.set_scale(star, vmath.vector3(0, 0, 1))
            gui.set_alpha(star, 1.0)
            gui.animate(star, gui.PROP_SCALE, vmath.vector3(1, 1, 1), gui.EASING_OUTBOUNCE, STAR_DURATION, (i - 1) * STAR_INTERVAL)
        end
    end

    -- Restart button appears after stars
    local btn_delay = star_count > 0 and (star_count - 1) * STAR_INTERVAL + STAR_DURATION or 0.3
    local btn = gui.get_node("btn_restart")
    gui.set_enabled(btn, true)
    gui.set_scale(btn, vmath.vector3(0, 0, 1))
    gui.animate(btn, gui.PROP_SCALE, vmath.vector3(1, 1, 1), gui.EASING_OUTBACK, RESTART_DURATION, btn_delay)
end

--- Reset all visuals to initial state
function M.reset_visuals()
    -- Reset cells
    for i = 1, 9 do
        local node = gui.get_node("cell_" .. i)
        gui.set_alpha(node, 0.0)
        gui.set_scale(node, vmath.vector3(1, 1, 1))
    end

    -- Reset collapse nodes
    local board_nodes = {"line_v1", "line_v2", "line_h1", "line_h2"}
    for _, name in ipairs(board_nodes) do
        gui.set_scale(gui.get_node(name), vmath.vector3(1, 1, 1))
    end

    -- Reset status text
    gui.set_text(gui.get_node("status_text"), "Turn: X")
    gui.set_color(gui.get_node("status_text"), vmath.vector4(0, 0, 0, 1))

    -- Hide result elements
    gui.set_alpha(gui.get_node("result_text"), 0.0)
    for i = 1, 3 do
        gui.set_alpha(gui.get_node("star_" .. i), 0.0)
    end
    gui.set_enabled(gui.get_node("btn_restart"), false)
end

return M
