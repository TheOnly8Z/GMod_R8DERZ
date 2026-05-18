function GM:GetRoundState()
    return GetGlobal2Int("R8DERZ_RoundState", 0)
end

function GM:IsRoundActive()
    return self:GetRoundState() ~= R8DERZ.ROUND_PREGAME and self:GetRoundState() ~= R8DERZ.ROUND_FINISHED
end
