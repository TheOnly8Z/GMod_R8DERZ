function GM:SetRoundState(state)
    SetGlobal2Int("R8DERZ_RoundState", state)
end

function GM:StartRound()
    self:ResetReady()

    R8DERZ.RoundPlayerCount = player.GetCount()

    -- Initialize spawn and escape areas
    self:InitializeSpawns()

    -- Initialize objectives
    self:InitializeObjectives()

    -- Initialize enemies
    self:SetAssaultState(false)

    -- Set round state
    self:SetRoundState(R8DERZ.ROUND_PLAYING)

    -- Spawn players
    for _, ply in player.Iterator() do
        ply:SetTeam(TEAM_RAIDERS)
        ply:Spawn()
    end

    PrintMessage(HUD_PRINTCENTER, "ROUND START")
end

function GM:StartEscape()

    -- Activate escape zone

    self:SetAssaultState(true)


    self:SetRoundState(R8DERZ.ROUND_ESCAPE)
end

function GM:FinishRound()
    PrintMessage(HUD_PRINTCENTER, "ROUND END")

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

        local ply_active = {}
        for _, ply in player.Iterator() do
            if ply:Team() == TEAM_RAIDERS and ply:Alive() then
                table.insert(ply_active, ply)
            end
        end

        --[[]
        if #ply_active == 0 then
            -- game over man, game over!
            self:FinishRound()
        end
        ]]

        if (self.NextNPCTick or 0) < CurTime() then
            self.NextNPCTick = CurTime() + 3

            self:SpawnEnemy()

            for entindex, npc in pairs(R8DERZ.SpawnedNPCS) do

                if not IsValid(npc) or npc:Health() <= 0 then
                    table.remove(R8DERZ.SpawnedNPCS, entindex)
                    continue
                end

                if self:GetAssaultState() and #ply_active > 0 and (not IsValid(npc:GetEnemy()) or npc:HasEnemyEluded()) then
                    -- lure to player position
                    local pos = ply_active[math.random(1, #ply_active)]:GetPos()

                    --npc:SetLastPosition(pos)
                    --npc:SetSchedule(SCHED_FORCED_GO_RUN)

                    npc:SetSchedule(SCHED_ALERT_WALK)
                    npc:NavSetGoalPos(pos)
                    npc:StartEngineTask(48, 0) -- TASK_RUN_PATH
                end
            end

        end
    end
end