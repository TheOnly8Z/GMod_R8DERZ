function GM:EntityTakeDamage(ent, dmginfo)

    local attacker = dmginfo:GetAttacker()
    local inflictor = dmginfo:GetInflictor()

    if ent:IsPlayer() then

        -- Prevent friendly fire (for now)
        if attacker:IsPlayer() and attacker ~= ent then
            dmginfo:ScaleDamage(0)
            return true
        end

    elseif ent:IsNPC() then

        -- some damage scaling?

    end
end