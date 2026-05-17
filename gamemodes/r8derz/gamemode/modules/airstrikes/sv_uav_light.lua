function R8DERZ:SpawnUAVLightPlane(ply)
    local pos, ang = R8DERZ:GetPlaneEnterPosAng(nil, 200)

    if !pos then
        ply:AddMoney(R8DERZ.Buyables.r8_uav_light.Price)
        return
    end

    local airdrop = ents.Create("r8_plane_uav_light")
    airdrop:SetPos(pos)
    airdrop:SetAngles(ang)
    airdrop:SetOwner(ply)
    airdrop:Spawn()
    airdrop:Activate()

    airdrop.Bounty = R8DERZ.Buyables.r8_uav_light.Price
end