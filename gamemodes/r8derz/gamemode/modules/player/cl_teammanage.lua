CreateClientConVar("r8_team_update_name", "")
CreateClientConVar("r8_team_update_col_r", "255")
CreateClientConVar("r8_team_update_col_g", "255")
CreateClientConVar("r8_team_update_col_b", "255")
CreateClientConVar("r8_team_update_open", "")

R8DERZ.InvitedToTeam = {}

function R8DERZ:CanJoinTeam(ply, p_team)
    if team.Joinable(p_team) then return true end

    if R8DERZ.ActiveTeamInvites[p_team] then
        return true
    end

    if ply:UserID() == p_team then return true end // this is YOUR team

    return false
end

net.Receive("r8_team_update", function(len, ply)
    local id = net.ReadUInt(8)
    local name = net.ReadString()
    local col = net.ReadColor()
    local open = net.ReadBool()

    team.SetUp(id, name, col, open or false)

end)

net.Receive("r8_team_invite", function(len, ply)
    local p_team = net.ReadUInt(8)
    local allow = net.ReadBool()
    R8DERZ.ActiveTeamInvites[p_team] = allow
end)

net.Receive("r8_team_disband", function(len, ply)
    local p_team = net.ReadUInt(8)
    R8DERZ:DisbandTeam(p_team)
end)

concommand.Add("r8_team_disband", function(ply, cmd, args)
    local p_team = ply:UserID()
    if p_team == TEAM_UNASSIGNED then return end

    R8DERZ:DisbandTeam(p_team)

    net.Start("r8_team_disband")
    net.SendToServer()
end)

concommand.Add("r8_team_update", function(ply, cmd, args)
    local name = GetConVar("r8_team_update_name"):GetString()
    local col = Color(GetConVar("r8_team_update_col_r"):GetInt(), GetConVar("r8_team_update_col_g"):GetInt(), GetConVar("r8_team_update_col_b"):GetInt())
    local open = GetConVar("r8_team_update_open"):GetBool()

    if !name then return end
    name = string.Trim(name)
    // limit to 64 characters
    if string.len(name) > 64 then
        name = string.sub(name, 1, 64)
    end

    net.Start("r8_team_update")
    net.WriteString(name)
    net.WriteColor(col)
    net.WriteBool(open)
    net.SendToServer()
end)

concommand.Add("r8_team_invite", function(ply, cmd, args)
    local playerid = tonumber(args[1])
    local allow = tobool(tonumber(args[2]))
    net.Start("r8_team_invite")
    net.WriteUInt(playerid, 8)
    net.WriteBool(allow)
    net.SendToServer()

    R8DERZ.InvitedToTeam[playerid] = allow
end)

concommand.Add("r8_team_join", function(ply, cmd, args)
    local id = tonumber(args[1])
    if not id then return end
    if not R8DERZ:CanJoinTeam(ply, id) then return end

    net.Start("r8_team_join")
    net.WriteUInt(id, 32)
    net.SendToServer()
end)

hook.Add("AddToolMenuTabs", "R8DRZ_TeamMenu", function()
    spawnmenu.GetToolMenu("R8DERZ", "R8DERZ", "icon16/heart.png")
end)

hook.Add("AddToolMenuCategories", "R8DRZ_TeamMenu", function()
    spawnmenu.AddToolCategory("R8DERZ", "Teams", "Teams")
end)

hook.Add("PopulateToolMenu", "R8DRZ_TeamMenu", function()
    spawnmenu.AddToolMenuOption("R8DERZ", "Teams", "Join", "Join", "", "", function(panel)
        panel:ClearControls()

        panel:Help("Join a team")

        local teamlist = vgui.Create("DListView", panel)
        teamlist:SetMultiSelect( false )
        teamlist:AddColumn("Team")
        teamlist:AddColumn("Leader")
        teamlist:AddColumn("Open")
        teamlist:AddColumn("Invited")
        teamlist:SetTall(300)

        panel:AddItem(teamlist)

        local function refreshlistview()
            teamlist:Clear()
            local teams = team.GetAllTeams()

            for k, v in pairs(teams) do
                if not v.Name then continue end
                if k == TEAM_SPECTATOR then continue end
                if k == TEAM_CONNECTING then continue end
                local teamleader = Player(k)
                local teamleadername = ""
                if IsValid(teamleader) then
                    teamleadername = teamleader:Nick()
                end
                local l = teamlist:AddLine(v.Name, teamleadername, v.Joinable and "Yes" or "No", R8DERZ.ActiveTeamInvites[k] and "Yes" or "No")
                l.ID = k
            end
        end

        function teamlist:DoDoubleClick(lineid, line)
            RunConsoleCommand("r8_team_join", line.ID)
        end

        refreshlistview()

        local joinbtn = panel:Button("Join")
        joinbtn.DoClick = function()
            local line = teamlist:GetSelectedLine()
            if not line then return end
            local id = teamlist:GetLine(line).ID
            RunConsoleCommand("r8_team_join", id)
        end

        local refreshbtn = panel:Button("Refresh")
        refreshbtn.DoClick = function()
            refreshlistview()
        end
    end)

    spawnmenu.AddToolMenuOption("R8DERZ", "Teams", "Create/Update", "Create/Update", "", "", function(panel)
        panel:ClearControls()

        panel:Help("Make a new team or update your existing team")

        RunConsoleCommand("r8_team_update_team", teamname)

        panel:TextEntry("Name", "r8_team_update_name")

        local colorpicker = vgui.Create("DColorMixer")
        colorpicker:SetPalette(true)
        colorpicker:SetAlphaBar(false)
        colorpicker:SetWangs(true)
        colorpicker:SetColor(Color(GetConVar("r8_team_update_col_r"):GetInt(), GetConVar("r8_team_update_col_g"):GetInt(), GetConVar("r8_team_update_col_b"):GetInt()))
        colorpicker.ValueChanged = function(self, col)
            RunConsoleCommand("r8_team_update_col_r", col.r)
            RunConsoleCommand("r8_team_update_col_g", col.g)
            RunConsoleCommand("r8_team_update_col_b", col.b)
        end

        panel:AddItem(colorpicker)

        local randombtn = panel:Button("Random Color")

        randombtn.DoClick = function()
            local col = ColorRand()
            colorpicker:SetColor(col)
            RunConsoleCommand("r8_team_update_col_r", col.r)
            RunConsoleCommand("r8_team_update_col_g", col.g)
            RunConsoleCommand("r8_team_update_col_b", col.b)
        end

        panel:CheckBox("Open To Anyone", "r8_team_update_open")

        panel:Button("Create/Update", "r8_team_update")

        panel:Help("This will join your team if you are not already in it")

        panel:Button("Disband Team", "r8_team_disband")
    end)

    spawnmenu.AddToolMenuOption("R8DERZ", "Teams", "Invite", "Invite", "", "", function(panel)
        panel:ClearControls()

        panel:Help("Allow players to join your team")

        local playerlist = vgui.Create("DListView", panel)
        playerlist:SetMultiSelect( false )
        playerlist:AddColumn("Name")
        playerlist:AddColumn("Invited")
        playerlist:SetTall(300)

        panel:AddItem(playerlist)

        local function refreshlistview()
            playerlist:Clear()
            local players = player.GetAll()

            for k, v in pairs(players) do
                if v == LocalPlayer() then continue end
                local l = playerlist:AddLine(v:Nick(), R8DERZ.InvitedToTeam[v:UserID()] and "Yes" or "No")
                l.ID = v:UserID()
            end
        end

        refreshlistview()

        local invitebtn = panel:Button("Allow")
        invitebtn.DoClick = function()
            local line = playerlist:GetSelectedLine()
            if not line then return end
            local id = playerlist:GetLine(line).ID
            RunConsoleCommand("r8_team_invite", id, 1)

            timer.Simple(0.1, function()
                refreshlistview()
            end)
        end

        local denybtn = panel:Button("Deny")
        denybtn.DoClick = function()
            local line = playerlist:GetSelectedLine()
            if not line then return end
            local id = playerlist:GetLine(line).ID
            RunConsoleCommand("r8_team_invite", id, 0)

            timer.Simple(0.1, function()
                refreshlistview()
            end)
        end

        local refreshbtn = panel:Button("Refresh")
        refreshbtn.DoClick = function()
            refreshlistview()
        end
    end)
end)