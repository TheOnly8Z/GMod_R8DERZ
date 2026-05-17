util.AddNetworkString("r8_updatemoney")

hook.Add("Initialize", "r8_money", function()
    sql.Query([[DROP TABLE IF EXISTS `r8_money`;]])

    sql.Query([[CREATE TABLE `r8_money` (
        sid64 BIGINT unsigned,
        balance BIGINT,
        earnings BIGINT,
        PRIMARY KEY (`sid64`)
    );]])
end)

local Player = FindMetaTable("Player")

function Player:SaveMoney()
    local sid64 = tostring(self:SteamID64() or 0)
    local amt = math.floor(self:GetNWInt("r8_money", 0))
    local earnings = math.floor(self:GetNWInt("r8_earnings", 0))

    local data = sql.Query("SELECT * FROM r8_money WHERE sid64 = " .. sid64 .. ";")
    if data then
        sql.Query("UPDATE r8_money SET balance = " .. amt .. ", earnings = " .. earnings .. " WHERE sid64 = " .. sid64 .. ";")
    else
        sql.Query("INSERT INTO r8_money ( sid64, balance, earnings ) VALUES ( " .. sid64 .. ", " .. amt .. "," .. earnings .. " )")
    end
end

function Player:LoadMoney()
    local sid64 = tostring(self:SteamID64() or 0)

    local data = sql.QueryRow("SELECT * FROM r8_money WHERE sid64 = " .. sid64 .. ";")
    if data then
        self:SetNWInt("r8_money", tonumber(data.balance))
        self:SetNWInt("r8_earnings", tonumber(data.earnings))
    else
        self:SetNWInt("r8_money", GetConVar("r8_money_starting"):GetInt())
        self:SetNWInt("r8_earnings", 0)
        sql.Query("INSERT INTO r8_money ( sid64, balance, earnings ) VALUES ( " .. sid64 .. ", " .. self:GetNWInt("r8_money", 0) .. "," .. "0" .. " )")
    end
end

hook.Add("PlayerInitialSpawn", "r8_money", function(ply)
    ply:LoadMoney()
end)

hook.Add("PlayerDisconnected", "r8_money", function(ply)
    ply:SaveMoney()
end)

hook.Add("ShutDown", "r8_money", function()
    for _, ply in ipairs(player.GetAll()) do
        ply:SaveMoney()
    end
end)

timer.Create("r8_money", 60, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if ply._money_dirty then
            ply:SaveMoney()
            ply._money_dirty = false
        end
    end
end)

function Player:SetMoney(amt)
    self._money_dirty = true
    self:SetNWInt("r8_money", math.floor(amt))
end

function Player:AddMoney(amt, no_notify, not_earnings)
    self._money_dirty = true

    if not no_notify then
        net.Start("r8_updatemoney")
            net.WriteInt(amt, 32)
            net.WriteInt(self:GetNWInt("r8_money", 0), 32) -- write anyways because we want to know the old amount (nwint refresh may not catch up)
        net.Send(self)
    end

    self:SetNWInt("r8_money", self:GetNWInt("r8_money", 0) + math.floor(amt))

    if not not_earnings and amt > 0 then
        self:SetNWInt("r8_earnings", self:GetNWInt("r8_earnings", 0) + math.floor(amt))
    end
end

hook.Add("DoPlayerDeath", "r8_money", function(ply, attacker, dmginfo)
    -- Drop money
    local loss = math.Round((ply:GetMoney() - GetConVar("r8_money_dropondeath_min"):GetInt()) * GetConVar("r8_money_dropondeath"):GetFloat())
    local max = GetConVar("r8_money_dropondeath_max"):GetInt()
    if max > 0 then
        loss = math.min(loss, max)
    end

    if loss > 0 then
        ply:AddMoney(-loss)
        if attacker ~= ply and attacker:IsPlayer() and GetConVar("r8_money_dropondeath_takemult"):GetFloat() > 0 then
            local give = math.ceil(loss * GetConVar("r8_money_dropondeath_takemult"):GetFloat())
            attacker:AddMoney(give)
            loss = loss - give
        end

        if loss > 0 then
            local ent = ents.Create("r8_money")
            ent:SetPos(ply:GetPos() + Vector(0, 0, 32))
            ent:SetAmount(loss)
            ent:Spawn()
        end
    end
end)

concommand.Add("r8_admin_addmoney", function(ply, cmd, args, argStr)
    if IsValid(ply) and not ply:IsAdmin() then return end

    if not args[1] then
        GAMEMODE:Hint(ply, 1, "You must specify a name and/or an amount!")
        return
    end

    local tgt = (tonumber(args[1]) and not args[2]) and ply or GAMEMODE:ParsePlayerName(args[1])
    if tgt == false then
        GAMEMODE:Hint(ply, 1, "That name is ambigious!")
        return
    elseif tgt == nil then
        GAMEMODE:Hint(ply, 1, "Can't find that player!")
        return
    end

    local amt = (tonumber(args[1]) and not args[2]) and tonumber(args[1]) or tonumber(args[2])
    if not amt then
        GAMEMODE:Hint(ply, 1, "Invalid amount!")
        return
    end
    amt = math.Round(amt)

    tgt:AddMoney(amt)
    if amt >= 0 then
        GAMEMODE:Hint(ply, 0, "You gave $" .. amt .. " to " .. tgt:GetName() .. ".")
    else
        GAMEMODE:Hint(ply, 0, "You took $" .. math.abs(amt) .. " from " .. tgt:GetName() .. ".")
    end

end)

concommand.Add("r8_admin_addmoney_all", function(ply, cmd, args, argStr)
    if IsValid(ply) and not ply:IsAdmin() then return end

    local amt = tonumber(args[1])
    if not amt then
        GAMEMODE:Hint(ply, 1, "Invalid amount!")
        return
    end
    amt = math.Round(amt)

    for _, e in pairs(player.GetAll()) do
        e:AddMoney(amt)
    end

    if amt >= 0 then
        GAMEMODE:Hint(ply, 0, "You gave everyone " .. GAMEMODE:FormatMoney(amt) .. "!")
    else
        GAMEMODE:Hint(ply, 0, "You took " .. GAMEMODE:FormatMoney(amt) .. " from everyone!")
    end
end)