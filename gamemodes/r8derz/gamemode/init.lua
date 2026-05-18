DEFINE_BASECLASS("gamemode_base")
AddCSLuaFile("shared.lua")
include("shared.lua")

R8DERZ.MAX_PLAYER_SCALING = 8

util.AddNetworkString("r8_player_loaded")

function GM:PlayerInitialSpawn(ply)

end

function GM:PlayerSpawn(ply, transiton)
    if not self:IsRoundActive() or ply:Team() == TEAM_SPECTATOR then
        ply:SetTeam(TEAM_SPECTATOR)
        ply:KillSilent()
        ply:Spectate(OBS_MODE_ROAMING)
        return
    end

    player_manager.SetPlayerClass(ply, "player_r8")
    ply.DeathTime2 = CurTime()
    ply:UnSpectate()
    ply:SetupHands()
    player_manager.OnPlayerSpawn(ply, transiton)
    player_manager.RunClass(ply, "Spawn")
    hook.Call("PlayerLoadout", GAMEMODE, ply)
    hook.Call("PlayerSetModel", GAMEMODE, ply)
end

function GM:PlayerLoadout(ply)
    player_manager.RunClass(ply, "Loadout")
end

function GM:PlayerDeathSound(ply)
    return true
end

function GM:PostPlayerDeath(ply)
    -- ply:SetTeam(TEAM_SPECTATOR)
end

function GM:PlayerDeathThink(ply)
    -- return true -- Blocks default spawn behavior
end

function GM:GetFallDamage(ply, speed)
    return speed / 20
end

function GM:CreateTeams()
    team.SetUp(TEAM_RAIDERS, "Raiders", Color(128, 200, 255), false)
end

function GM:Tick()
    self:ThinkRoundState()

    self:ThinkObjectives()
end

net.Receive("r8_player_loaded", function(len, ply)
    if ply.FullyLoaded then return end

    if GAMEMODE:GetRoundState() ~= R8DERZ.ROUND_PREGAME then
        GAMEMODE:SyncAllObjectives(ply)
    end

    ply.FullyLoaded = true
end)