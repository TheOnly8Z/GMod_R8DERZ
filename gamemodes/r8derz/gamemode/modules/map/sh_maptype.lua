-- "Blitz": close quarters, 1 main obj (~15min)
R8DERZ.MAPTYPE_SMALL = 0

-- "Raid": ground vehicles, 1 main obj, 0-2 side objs (~30min)
R8DERZ.MAPTYPE_MEDIUM = 1

-- "Expedition": air spawns, ground + air vehicles, 2 main obj, 3 side objectives (~45min)
R8DERZ.MAPTYPE_LARGE = 2

R8DERZ.MapTypePresets = {
    ["gm_cold_autumn"] = R8DERZ.MAPTYPE_SMALL
}

function GM:GetMapType()
    local map = string.lower(game.GetMap())

    if R8DERZ.MapTypePresets[map] then return R8DERZ.MapTypePresets[map] end

    return R8DERZ.MAPTYPE_SMALL
end