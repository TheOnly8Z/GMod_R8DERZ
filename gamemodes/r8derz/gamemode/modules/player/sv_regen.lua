-- Player health regen

hook.Add("PlayerTick", "R8DRZ_PlayerTickRegen", function(ply)
    if ply:Health() < ply:GetMaxHealth() and (ply:GetNWFloat("r8_lastdamagetime", 0) + 5) <= CurTime() then
        local tps = 1 / engine.TickInterval()

        local healthpersecond = 5
        if ply:HasBoughtEntity("r8_regen_boost", true, false) then
            healthpersecond = 25
        end

        local ticksbetweenheal = tps / healthpersecond

        if engine.TickCount() % math.ceil(ticksbetweenheal) == 0 then
            ply:SetHealth(math.min(ply:Health() + 1, ply:GetMaxHealth()))
        end
    end
end)

hook.Add("EntityTakeDamage", "R8DRZ_PlayerTakeDamageRegen", function(ent, dmginfo)
    if ent:IsPlayer() then
        ent:SetNWFloat("r8_lastdamagetime", CurTime())
    end
end)