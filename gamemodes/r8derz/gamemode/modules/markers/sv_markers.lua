util.AddNetworkString("r8_marker_add")
util.AddNetworkString("r8_marker_kill")

R8DERZ.CurrentMarkerID = 0

function R8DERZ:CreateMarker(name, owner, pos, ent, timeout)
    for i = 1, 512 do
        local id = (R8DERZ.CurrentMarkerID + i) % 512
        if id == 0 or R8DERZ.ActiveMarkers[id] then continue end

        R8DERZ.ActiveMarkers[id] = {
            marker = name,
            owner = owner,
            pos = pos,
            ent = ent,
            timeout = timeout and (CurTime() + timeout),
        }

        R8DERZ.CurrentMarkerID = id
        return id
    end
    error("Failed to create marker?")
end

function R8DERZ:SendMarker(id, ply)
    local marker = R8DERZ.ActiveMarkers[id]
    if !marker then return end

    net.Start("r8_marker_add")
    net.WriteUInt(id, 9)
    net.WriteString(marker.marker)
    net.WriteEntity(marker.owner or NULL)
    net.WriteVector(marker.pos or Vector(0, 0, 0))
    net.WriteEntity(marker.ent or NULL)
    net.WriteFloat(marker.timeout or -1)

    if ply then
        net.Send(ply)
    else
        net.Broadcast()
    end
end

function R8DERZ:KillMarker(id, instant)
    local marker = R8DERZ.ActiveMarkers[id]
    if !marker then return end

    net.Start("r8_marker_kill")
    net.WriteUInt(id, 9)
    net.WriteBool(instant)
    net.Broadcast()

    R8DERZ.ActiveMarkers[id] = nil
end

hook.Add("DoPlayerDeath", "R8DRZ_MarkDeath", function(ply, attacker, dmginfo)

    if ply.LastDeathMarkerID then
        R8DERZ:KillMarker(ply.LastDeathMarkerID, true)
    end

    local id = R8DERZ:CreateMarker("death", ply, ply:GetPos())
    R8DERZ:SendMarker(id, ply)
    ply.LastDeathMarkerID = id
end)