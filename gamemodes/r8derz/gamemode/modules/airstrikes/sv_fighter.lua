function R8DERZ:SpawnFighterPlane(ply)
    local pos, ang = R8DERZ:GetPlaneEnterPosAng(nil, 200)

    if !pos then
        ply:AddMoney(R8DERZ.Buyables.r8_fighter.Price)
        return
    end

    local airdrop = ents.Create("r8_plane_fighter")
    airdrop:SetPos(pos)
    airdrop:SetAngles(ang)
    airdrop:SetOwner(ply)
    airdrop:Spawn()
    airdrop:Activate()

    local id = R8DERZ:CreateMarker("fighter", ply, nil, nil, 15)
    R8DERZ:SendMarker(id, ply)
    airdrop.MarkerID = id

    airdrop.Bounty = R8DERZ.Buyables.r8_fighter.Price
end