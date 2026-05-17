function GM:CheckReady()
    local ready = true
    local count = 0
    for _, ply in player.Iterator() do
        if ply:GetNWBool("R8_RoundReady") then
            count = count + 1
        else
            ready = false
        end
    end

    SetGlobal2Bool("R8_RoundReady", ready and count >= 1)
    return count
end

function GM:ResetReady()
    for _, ply in player.Iterator() do
        ply:SetNWBool("R8_RoundReady", false)
    end
end

function GM:ShowSpare2(ply)
    if self:GetRoundState() ~= R8DERZ.ROUND_PREGAME then return end

    ply:SetNWBool("R8_RoundReady", not ply:GetNWBool("R8_RoundReady"))

    local count = self:CheckReady()

    PrintMessage(HUD_PRINTCENTER, count .. " / " .. player.GetCount() .. " players ready")
end

hook.Add("PlayerConnect", "R8DERZ_ReadyUp", function(name, ip)
    GAMEMODE:CheckReady()
end)
