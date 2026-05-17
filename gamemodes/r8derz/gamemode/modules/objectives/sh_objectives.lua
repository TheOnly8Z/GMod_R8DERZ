R8DERZ.Objectives = R8DERZ.Objectives or {}

R8DERZ.ActiveObjectives = R8DERZ.ActiveObjectives or {}

function GM:LoadObjectives()

    R8DERZ.Objectives = {}

    local path = GAMEMODE.FolderName .. "/gamemode/data/objectives/"
    for _, f in SortedPairs(file.Find(path .. "*.lua", "LUA"), false) do
        OBJ = {}
        AddCSLuaFile(path .. "/" .. f)
        include(path .. "/" .. f)

        local shortname = string.Replace(f, ".lua", "")

        R8DERZ.Objectives[shortname] = OBJ

        print(shortname)
    end
end