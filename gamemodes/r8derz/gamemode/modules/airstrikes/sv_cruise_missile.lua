function R8DERZ:SpawnCruiseMissilePlane(droppos, ply)
    local pos, ang = R8DERZ:GetPlaneEnterPosAng(droppos, 20)

    if !pos then
        ply:AddMoney(R8DERZ.Buyables.r8_cruise_missile.Price)
        return
    end

    local airdrop = ents.Create("r8_cruise_missile")
    airdrop:SetPos(pos)
    airdrop:SetAngles(ang)
    airdrop:SetOwner(ply)
    airdrop.ShootEntData.Target = droppos
    airdrop:Spawn()
    airdrop:Activate()

    local eta = ((droppos + Vector(0, 0, 5000)) - pos):Length() / 3000 + 0.25
    local id = R8DERZ:CreateMarker("cruise_missile", ply, droppos, nil, eta)
    R8DERZ:SendMarker(id, ply)

    airdrop.MarkerID = id

    airdrop.Bounty = R8DERZ.Buyables.r8_cruise_missile.Price
end