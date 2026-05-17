util.AddNetworkString("r8_nuke")
util.AddNetworkString("r8_gameover")

R8DERZ.NukeIsICBM = false

hook.Add("PlayerDeathThink", "R8DRZ_PlayerDeathThinkEndgame", function(ply)
    if R8DERZ.GameOver then return false end
end)

function R8DERZ:SyncNuke(isicbm)
    R8DERZ.NukeIsICBM = isicbm

    local armed = IsValid(R8DERZ.ActiveNuke) and (isicbm or R8DERZ.ActiveNuke:GetArmed())

    net.Start("r8_nuke")
        net.WriteBool(armed)
        if armed then
            net.WriteEntity(R8DERZ.ActiveNuke) -- Not guaranteed to exist on client due to PVS nands
            net.WriteString(isicbm and R8DERZ.ActiveNuke:GetOwner():Nick() or R8DERZ.ActiveNuke:CPPIGetOwnerName())
            net.WriteVector(R8DERZ.ActiveNuke:GetPos())
            net.WriteFloat(isicbm and 0 or R8DERZ.ActiveNuke:GetArmTime())
            net.WriteBool(R8DERZ.NukeIsICBM)
        end
    net.Broadcast()
end


function R8DERZ:SetGameOver()
    R8DERZ.GameOver = true
    net.Start("r8_gameover")
        net.WriteBool(true)
    net.Broadcast()
end

timer.Create("R8DRZ_NukeSync", 3, 0, function()
    if IsValid(R8DERZ.ActiveNuke) and (R8DERZ.NukeIsICBM or R8DERZ.ActiveNuke:GetArmed()) then
        R8DERZ:SyncNuke(R8DERZ.NukeIsICBM)
    end
end)