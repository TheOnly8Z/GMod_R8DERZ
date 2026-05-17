function GM:SetRoundState(state)
    SetGlobal2Int("R8DERZ_RoundState", state)
end

function GM:StartRound()
    self:ResetReady()

    -- Initialize objectives
    self:InitializeObjectives()

    -- Initialize spawn and escape areas
    self:InitializeSpawns()

    -- Initialize enemies

    -- Spawn players
    R8DERZ.RoundPlayerCount = 0
    for _, ply in player.Iterator() do
        ply:SetTeam(TEAM_RAIDERS)
        ply:Spawn()
        R8DERZ.RoundPlayerCount = R8DERZ.RoundPlayerCount + 1
    end

    self:SetRoundState(R8DERZ.ROUND_PLAYING)
end

function GM:StartEscape()

    -- Activate escape zone

    self:SetRoundState(R8DERZ.ROUND_ESCAPE)
end

function GM:FinishRound()
    self:SetRoundState(R8DERZ.ROUND_FINISHED)
end

function GM:ThinkRoundState()
    local rs = self:GetRoundState()

    --if (self.NextRoundStateThink or 0) < CurTime() then return end
    --self.NextRoundStateThink = CurTime() + 0.1

    if rs == R8DERZ.ROUND_PREGAME then
        -- count
        if GetGlobal2Bool("R8_RoundReady") then
            local cd = GetGlobalFloat("R8_RoundCountdown", -1)
            if cd <= 0 then
                SetGlobalFloat("R8_RoundCountdown", CurTime() + 3)
            elseif cd <= CurTime() then
                self:StartRound()
            end
        else
            SetGlobalFloat("R8_RoundCountdown", -1)
        end

    elseif rs == R8DERZ.ROUND_FINISHED then
        -- something about map vote ig
    else -- ROUND_PLAYING or ROUND_ESCAPE

        local ply_active = 0
        for _, ply in player.Iterator() do
            if ply:Team() == TEAM_RAIDERS then
                ply_active = ply_active + 1
            end
        end

    end
end