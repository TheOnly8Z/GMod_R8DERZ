DEFINE_BASECLASS("gamemode_base")
AddCSLuaFile("shared.lua")
include("shared.lua")

TEAM_RAIDERS = 1

function GM:PlayerInitialSpawn(ply)
    ply:SetTeam(TEAM_SPECTATOR)
    ply:KillSilent()
    ply:Spectate(OBS_MODE_ROAMING)
end

function GM:PlayerSpawn(ply, transiton)
    if ply:Team() == TEAM_SPECTATOR then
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
    ply:SetTeam(TEAM_SPECTATOR)
end

function GM:PlayerDeathThink(ply)
    return true -- Blocks default spawn behavior
end

function GM:GetFallDamage(ply, speed)
    return speed / 20
end

function GM:CreateTeams()
    team.SetUp(TEAM_RAIDERS, "Raiders", Color(128, 200, 255), false)
end

function GM:Tick()

    self:ThinkRoundState()
end