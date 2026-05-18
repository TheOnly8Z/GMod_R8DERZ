DEFINE_BASECLASS( "gamemode_base" )

GM.Name 	= "R8DERZ"
GM.Author 	= "8Z"
GM.Email 	= "888888zombies@gmail.com"
GM.Website 	= ""

R8DERZ = {}

TEAM_RAIDERS = 1

DeriveGamemode("sandbox")

-- Load modules
local path = GM.FolderName .. "/gamemode/modules/"
local modules, folders = file.Find(path .. "*", "LUA")

for _, v in ipairs(modules) do
    if string.GetExtensionFromFilename(v) ~= "lua" then continue end
    include(path .. v)
end

for _, folder in SortedPairs(folders, false) do
    if folder == "." or folder == ".." then continue end

    -- Shared modules
    for _, f in SortedPairs(file.Find(path .. folder .. "/sh_*.lua", "LUA"), false) do
        AddCSLuaFile(path .. folder .. "/" .. f)
        include(path .. folder .. "/" .. f)
    end

    -- Server modules
    if SERVER then
        for _, f in SortedPairs(file.Find(path .. folder .. "/sv_*.lua", "LUA"), false) do
            include(path .. folder .. "/" .. f)
        end
    end

    -- Client modules
    for _, f in SortedPairs(file.Find(path .. folder .. "/cl_*.lua", "LUA"), false) do
        AddCSLuaFile(path .. folder .. "/" .. f)

        if CLIENT then
            include(path .. folder .. "/" .. f)
        end
    end
end

-- vgui
local path_vgui = GM.FolderName .. "/gamemode/vgui/"
for _, f in SortedPairs(file.Find(path_vgui .. "*.lua", "LUA"), false) do
    AddCSLuaFile(path_vgui .. f)

    if CLIENT then
        include(path_vgui .. f)
    end
end

include("player_class/player_r8.lua")


function GM:PostGamemodeLoaded()
    BaseClass.PostGamemodeLoaded(self)

    self:LoadObjectives()

    if SERVER then
        self:GenerateRandomWeaponLists()

        self:ParseNodeFile()
    end

    physenv.SetPerformanceSettings({
        MaxVelocity = 10000
    })
end

function GM:OnReloaded()
    self:LoadObjectives()
end