R8DERZ.ActiveTeamInvites = {}
// on CLIENT:
// [teamid] = bool allow

// on  SERVER:
// [teamid] = {int userid = bool allow, int userid = bool allow...}

// automatically assign players to TEAM_UNASSIGNED

hook.Add("PlayerInitialSpawn", "R8DRZ_TeamAssign", function(ply)
    ply:SetTeam(TEAM_UNASSIGNED)
    R8DERZ:SyncTeams()
end)

// Make changes to base teams at map load

hook.Add("InitPostEntity", "R8DRZ_TeamInit", function()
    local col = team.GetColor(TEAM_UNASSIGNED)
    team.SetUp(TEAM_UNASSIGNED, "R8DERZ", col, true)
end)

function R8DERZ:DisbandTeam(teamid)
    local teamstable = team.GetAllTeams()

    if SERVER then
        for k, v in pairs(team.GetPlayers(teamid)) do
            v:SetTeam(TEAM_UNASSIGNED)
        end
        R8DERZ:SyncTeamDisband(teamid)
    end

    teamstable[teamid] = nil
end