local M = {}

local PLAYER_NAME = { [1] = "X", [2] = "O" }
local PLAYER_TEX = { [1] = "X", [2] = "0" }

function M.new()
    return {
        board = {0, 0, 0, 0, 0, 0, 0, 0, 0},
        current_player = 1,
        move_count = 0,
        x_moves = 0,
        o_moves = 0,
        game_over = false,
    }
end

function M.reset(state)
    state.board = {0, 0, 0, 0, 0, 0, 0, 0, 0}
    state.current_player = 1
    state.move_count = 0
    state.x_moves = 0
    state.o_moves = 0
    state.game_over = false
    return state
end

--- Apply a move. Returns true if move was applied, false if illegal.
function M.apply_move(state, cell_index)
    if state.game_over then return false end
    if state.board[cell_index] ~= 0 then return false end

    state.board[cell_index] = state.current_player
    state.move_count = state.move_count + 1

    if state.current_player == 1 then
        state.x_moves = state.x_moves + 1
    else
        state.o_moves = state.o_moves + 1
    end

    return true
end

function M.switch_player(state)
    state.current_player = state.current_player == 1 and 2 or 1
end

function M.current_player_name(state)
    return PLAYER_NAME[state.current_player]
end

function M.current_player_tex(state)
    return PLAYER_TEX[state.current_player]
end

function M.winner_moves(state, result)
    if result == "X" then return state.x_moves
    elseif result == "O" then return state.o_moves
    else return 0 end
end

return M
