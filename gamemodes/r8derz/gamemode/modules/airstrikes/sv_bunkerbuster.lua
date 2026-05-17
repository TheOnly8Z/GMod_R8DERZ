function R8DERZ:SpawnBunkerBusterPlane(ply, droppos)
    local pos, ang = R8DERZ:GetPlaneEnterPosAng(droppos, 500)

    if !pos then
        ply:AddMoney(R8DERZ.Buyables.r8_bomb_marker.Price)
        return
    end

    local airdrop = ents.Create("r8_plane_bomber")
    airdrop:SetPos(pos)
    airdrop:SetAngles(ang)
    airdrop:SetOwner(ply)
    airdrop.DropPos = droppos
    airdrop:Spawn()
    airdrop:Activate()

    local eta = (droppos - pos):Length() / 1300
    local id = R8DERZ:CreateMarker("bunker_buster", ply, droppos, nil, eta)
    R8DERZ:SendMarker(id, ply)

    airdrop.MarkerID = id

    airdrop.Bounty = R8DERZ.Buyables.r8_bomb_marker.Price
end