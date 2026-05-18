R8DERZ.MapTypePresets = {
    ["gm_cold_autumn"] = R8DERZ.MAPTYPE_SMALL,
    ["gm_everpine_mall"] = R8DERZ.MAPTYPE_SMALL,
    ["gm_mallparking"] = R8DERZ.MAPTYPE_MEDIUM,
    ["gm_avalon"] = R8DERZ.MAPTYPE_MEDIUM,
    ["gm_boreas"] = R8DERZ.MAPTYPE_LARGE,
    ["gm_customs_big_red"] = R8DERZ.MAPTYPE_LARGE,
}

function GM:GetMapType()
    -- local map = string.lower(game.GetMap())
    -- if R8DERZ.MapTypePresets[map] then return R8DERZ.MapTypePresets[map] end

    return R8DERZ.MAPTYPE_SMALL
end