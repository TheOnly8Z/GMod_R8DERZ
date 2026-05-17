-- Not in game yet
R8DERZ.ROUND_PREGAME = 0

-- players in level 
R8DERZ.ROUND_PLAYING = 1

-- triggered escape sequence
R8DERZ.ROUND_ESCAPE = 2

-- post-game, win or lose
R8DERZ.ROUND_FINISHED = 3

function GM:GetRoundState()
    return GetGlobal2Int("R8DERZ_RoundState", 0)
end

function GM:IsRoundActive()
    return self:GetRoundState() ~= R8DERZ.ROUND_PREGAME and self:GetRoundState() ~= R8DERZ.ROUND_FINISHED
end
