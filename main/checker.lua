local M = {}

local lines = {
    {1, 2, 3}, {4, 5, 6}, {7, 8, 9},
    {1, 4, 7}, {2, 5, 8}, {3, 6, 9},
    {1, 5, 9}, {3, 5, 7},
}

function M.check(board, move_count)
    if move_count < 5 then
        return nil
    end

    for _, line in ipairs(lines) do
        local a, b, c = board[line[1]], board[line[2]], board[line[3]]
        if a ~= 0 and a == b and b == c then
            return a == 1 and "X" or "O"
        end
    end

    if move_count == 9 then
        return "draw"
    end

    return nil
end

return M
