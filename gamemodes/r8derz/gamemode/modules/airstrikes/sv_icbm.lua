function R8DERZ:SpawnICBMPlane(ply)
    local droppos = ply:GetPos() + Vector(0, 0, 64)

    local pos, ang = R8DERZ:GetPlaneEnterPosAng(droppos, 20)

    if !pos then
        ply:AddMoney(R8DERZ.Buyables.r8_icbm.Price)
        return
    end

    local airdrop = ents.Create("r8_icbm")
    airdrop:SetPos(pos - Vector(0, 0, 1000))
    airdrop:SetAngles(ang)
    airdrop:SetOwner(ply)
    airdrop.ShootEntData.Target = droppos
    airdrop:Spawn()
    airdrop:Activate()
end