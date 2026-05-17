function R8DERZ:SpawnPaveLowPlane(ply)
    local pos, ang = R8DERZ:GetPlaneEnterPosAng(nil, 500)

    if !pos then
        ply:AddMoney(R8DERZ.Buyables.r8_pavelow.Price)
        return
    end

    local airdrop = ents.Create("r8_plane_pavelow")
    airdrop:SetPos(pos)
    airdrop:SetAngles(ang)
    airdrop:SetOwner(ply)
    airdrop.LoiterPos = Vector(ply:GetPos().x, ply:GetPos().y, pos.z)
    airdrop:Spawn()
    airdrop:Activate()

    local id = R8DERZ:CreateMarker("pave_low", ply, ply:GetPos(), nil, 150)
    R8DERZ:SendMarker(id, ply)
    airdrop.MarkerID = id

    airdrop.Bounty = R8DERZ.Buyables.r8_pavelow.Price
end