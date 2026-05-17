net.Receive("r8_marker_add", function()
    local id = net.ReadUInt(9)
    R8DERZ.ActiveMarkers[id] = {}
    R8DERZ.ActiveMarkers[id].marker = net.ReadString()
    R8DERZ.ActiveMarkers[id].owner = net.ReadEntity()
    R8DERZ.ActiveMarkers[id].pos = net.ReadVector()
    R8DERZ.ActiveMarkers[id].ent = net.ReadEntity()
    R8DERZ.ActiveMarkers[id].timeout = net.ReadFloat()
    R8DERZ.ActiveMarkers[id].starttime = CurTime()

    if R8DERZ.ActiveMarkers[id].pos == Vector(0, 0, 0) then R8DERZ.ActiveMarkers[id].pos = nil end
    if R8DERZ.ActiveMarkers[id].timeout < 0 then R8DERZ.ActiveMarkers[id].timeout = nil end
    if !IsValid(R8DERZ.ActiveMarkers[id].ent) then R8DERZ.ActiveMarkers[id].ent = nil end
    if !IsValid(R8DERZ.ActiveMarkers[id].owner) then R8DERZ.ActiveMarkers[id].owner = nil end

    if IsValid(R8DERZ.ActiveMarkers[id].owner) and R8DERZ.ActiveMarkers[id].owner:IsPlayer() then
        R8DERZ.ActiveMarkers[id].color = team.GetColor(R8DERZ.ActiveMarkers[id].owner:Team())
        R8DERZ.ActiveMarkers[id].color.r = R8DERZ.ActiveMarkers[id].color.r * 0.5 + 255 * 0.5
        R8DERZ.ActiveMarkers[id].color.g = R8DERZ.ActiveMarkers[id].color.g * 0.5 + 255 * 0.5
        R8DERZ.ActiveMarkers[id].color.b = R8DERZ.ActiveMarkers[id].color.b * 0.5 + 255 * 0.5
    else
        R8DERZ.ActiveMarkers[id].color = Color(255, 255, 255)
    end
end)

net.Receive("r8_marker_kill", function()
    local id = net.ReadUInt(9)
    if !R8DERZ.ActiveMarkers[id] then return end
    local instant = net.ReadBool()
    if instant then
        R8DERZ.ActiveMarkers[id] = nil
    else
        R8DERZ.ActiveMarkers[id].timeout = CurTime() + 5
        R8DERZ.ActiveMarkers[id].killed = true
    end
end)

local CLR_B2 = Color(0, 0, 0, 100)

hook.Add("HUDPaint", "R8DRZ_Markers", function()
    local ply = LocalPlayer()
    if !IsValid(ply) or !ply:Alive() then return end

    local marker_pos = {}
    cam.Start3D()
        for id, v in pairs(R8DERZ.ActiveMarkers) do
            if R8DERZ.ActiveMarkers[id].killed then
                if CurTime() >= R8DERZ.ActiveMarkers[id].timeout then
                    R8DERZ.ActiveMarkers[id] = nil
                    continue
                else
                    R8DERZ.ActiveMarkers[id].alpha = Lerp((math.sin(CurTime() * math.pi * 5) + 1) / 2, 0.5, 1)
                end
            elseif (R8DERZ.ActiveMarkers[id].timeout or 0) > 0 and CurTime() >= R8DERZ.ActiveMarkers[id].timeout then
                R8DERZ.ActiveMarkers[id].alpha = Lerp((CurTime() - R8DERZ.ActiveMarkers[id].timeout) / 3, 1, 0)
                if R8DERZ.ActiveMarkers[id].alpha == 0 then
                    R8DERZ.ActiveMarkers[id] = nil
                    continue
                end
            elseif CurTime() - R8DERZ.ActiveMarkers[id].starttime <= 0.5 then
                R8DERZ.ActiveMarkers[id].alpha = Lerp((CurTime() - R8DERZ.ActiveMarkers[id].starttime) / 0.5, 0, 1)
            else
                R8DERZ.ActiveMarkers[id].alpha = 1
            end
            if IsValid(v.ent) then
                marker_pos[id] = {v.ent:WorldSpaceCenter(), v.ent:WorldSpaceCenter():ToScreen()}
            elseif v.pos then
                marker_pos[id] = {v.pos, v.pos:ToScreen()}
            end
        end
    cam.End3D()

    local a2 = surface.GetAlphaMultiplier()
    for id, v in pairs(marker_pos) do
        local markertbl = R8DERZ.Markers[R8DERZ.ActiveMarkers[id].marker]

        local a = R8DERZ.ActiveMarkers[id].alpha or 1
        surface.SetAlphaMultiplier(a * a2)

        local ply_dist = EyePos():DistToSqr(v[1])
        local s = math.Clamp(1 - ply_dist / 8192 ^ 2, 0.5, 1) * 64
        local x, y = v[2].x, v[2].y
        local clr = R8DERZ.ActiveMarkers[id].color

        local mouse_dist = math.sqrt(math.abs(ScrW() * 0.5 - x) ^ 2 + math.abs(ScrH() * 0.5 - y) ^ 2)
        local mouse_range = CGSS(math.Clamp(1 - ply_dist / 2048 ^ 2, 0.1, 1) * 300)
        if mouse_dist < mouse_range then
            local y2 = y - s / 2 - 2
            if R8DERZ.ActiveMarkers[id].owner and R8DERZ.ActiveMarkers[id].owner ~= LocalPlayer() then
                GAMEMODE:ShadowText(IsValid(R8DERZ.ActiveMarkers[id].owner) and R8DERZ.ActiveMarkers[id].owner:GetName() or "UNKNOWN", "CGHUD_24_Unscaled", x, y2, clr, CLR_B2, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, true)
                y2 = y2 - 22
            end
            GAMEMODE:ShadowText(markertbl.name, "CGHUD_24_Unscaled", x, y2, clr, CLR_B2, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, true)
            if (R8DERZ.ActiveMarkers[id].timeout or 0) > 0 then
                local tt = R8DERZ.ActiveMarkers[id].killed and "INTERCEPTED" or string.ToMinutesSeconds(math.max(0, R8DERZ.ActiveMarkers[id].timeout - CurTime()))
                GAMEMODE:ShadowText(tt, "CGHUD_24_Unscaled", x, y + s / 2, clr, CLR_B2, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, true)
            end
        end

        surface.SetDrawColor(clr:Unpack())
        surface.SetMaterial(markertbl.mat)
        surface.DrawTexturedRect(x - s * 0.5, y - s * 0.5, s, s)
    end
    surface.SetAlphaMultiplier(a2)
end)