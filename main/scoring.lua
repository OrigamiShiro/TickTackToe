local M = {}

--- Calculate star count based on winner's move count
--- @param winner_moves number
--- @return number 0-3
function M.star_count(winner_moves)
    if winner_moves <= 0 then return 0 end
    if winner_moves == 3 then return 3
    elseif winner_moves <= 5 then return 2
    else return 1 end
end

return M
