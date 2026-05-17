R8DERZ.GroundNodeVectors = nil

-- local defaultrels = {"ww_frag_thrown D_FR 99", "ww_stun_thrown D_FR 99"}

local SIZEOF_INT = 4
local SIZEOF_SHORT = 2
local AINET_VERSION_NUMBER = 37

local mindist = 2000 * 2000
local maxdist = math.huge

local function createEnemyNPC()
    local c = 0

    if not R8DERZ.GroundNodeVectors or table.Count(R8DERZ.GroundNodeVectors) == 0 then
        return
    end

    -- print( "Attempted to spawn new batch of NPCs!" )
    for i, k in pairs(ents.GetAll()) do
        if k:IsNPC() then
            c = c + 1
        end
    end

    if c >= GetConVar("r8_npc_max"):GetInt() then return end
    local a = R8DERZ.GroundNodeVectors[math.random(#R8DERZ.GroundNodeVectors)]

    if not a then
        return
    end

    for i, k in player.Iterator() do
        local dot = (k:GetPos() - a):GetNormalized():Dot(k:GetAngles():Forward())
        local distSqr = k:GetPos():DistToSqr(a)

        debugoverlay.Sphere(a, 32, 30, Color(255, 255, 255, 0), true)
        debugoverlay.Text((a - k:GetPos()):GetNormalized() * 16, dot)
        debugoverlay.Line(k:GetPos(), a, 30, distSqr >= maxdist and Color(0, 255, 0) or (distSqr <= mindist and Color(255, 0, 0) or Color(255, 255, 0)), true)

        if (distSqr < mindist) or (distSqr > maxdist --[[ or (k:GetPos() - a):Dot(k:GetAngles():Forward()) > 0 ]]) then return end --k:VisibleVec( a )

        debugoverlay.Sphere(a, 128, 30, Color(0, 255, 0, 0), true)
    end

    local squad = table.Random(R8DERZ.Enemies)
    local tospawn = math.random(squad["minsize"], squad["maxsize"])

    for i = 1, tospawn do
        wp = nil

        if squad["wpn"] then
            wp = table.Random(squad["wpn"])
        end

        local va = a + Vector(0, 0, 8)
        -- Spawn enemies in a circle
        local ang = i * (360 / tospawn)
        va.x = va.x + math.cos(math.rad(ang)) * 128
        va.y = va.y + math.sin(math.rad(ang)) * 128

        local tr = util.TraceHull({
            start = va,
            endpos = va,
            mins = Vector(-16, -16, 0),
            maxs = Vector(16, 16, 64),
            mask = MASK_SOLID_BRUSHONLY
        })

        if tr.StartSolid or tr.Hit or tr.Fraction < 1 then continue end

        local enemy = ents.Create(squad["class_type"])
        if not enemy:IsValid() then return end

        enemy:SetPos(va)
        enemy:SetAngles(Angle(0, math.random(0, 360), 0))
        enemy.R8DRZ_Spawned = true

        if squad["model"] then
            enemy:SetModel(squad["model"])
        end

        enemy.lootchance = squad.lootchance or 0.5
        enemy.loot = squad.loot or {}

        enemy:Spawn()

        if wp then
            enemy:Give(wp)
        end

        for _, k in pairs(squad["rels"]) do
            enemy:AddRelationship(k)
        end

        if enemy:GetClass() == "npc_stalker" then
            enemy:SetSaveValue("m_iPlayerAggression", 1)
        end

        -- for i, k in pairs(defaultrels) do
        --     enemy:AddRelationship(k)
        -- end

        if squad["bounty"] then
            enemy.bounty = squad["bounty"]
        end

        enemy:SetHealth(squad["hp"])
        enemy:SetMaxHealth(squad["hp"])
        enemy:SetCurrentWeaponProficiency(squad["prof"])
        enemy.DamageMult = squad["dmgmult"] or 1
        enemy:Fire("StartPatrolling")
        enemy:Fire("SetReadinessHigh")
        enemy:SetNPCState(NPC_STATE_COMBAT)
        -- print("Enemy spawned at " .. tostring(a))
    end
end

function GM:OnNPCKilled(npc, atk, inf)
    -- Spawn money entity
    if npc.bounty and npc.PlayerDamaged then
        -- local money = ents.Create("r8_money")
        -- money:SetAngles(AngleRand())
        -- money:SetPos(npc:GetPos())
        -- money:SetAmount(math.Round(npc.bounty * math.Rand(0.9, 1.1)))
        -- money:Spawn()
        local wasplayer = false

        local money = npc.bounty

        -- for every 10 minutes that pass, the money will be increased by 25%

        money = money * R8DERZ:GetMoneyRampUp()

        if atk:IsPlayer() then
            atk:AddMoney(math.Round(money * math.Rand(0.9, 1.1)))
            wasplayer = true
        elseif npc:IsOnFire() and IsValid(npc.PlayerDamaged) then
            -- Combine NPCs with fire death logic attribute kills to themselves
            npc.PlayerDamaged:AddMoney(math.Round(money * math.Rand(0.9, 1.1)))
            wasplayer = true
        end

        if wasplayer then
            local lootchance = npc.lootchance or 0
            local loot = npc.loot

            if loot and math.random() <= lootchance then
                local lootent = table.Random(table.GetKeys(loot))

                if lootent then
                    for i = 1, loot[lootent] do
                        local ent = ents.Create(lootent)
                        ent:SetPos(npc:GetPos() + Vector(0, 0, 32) + (VectorRand() * 4))
                        ent:SetAngles(AngleRand())
                        ent:Spawn()
                    end
                end
            end
        end
    end
end

--[[]
timer.Create("R8DERZ - Spawn NPCs", 5, 0, function()
    if GetConVar("r8_dev_lonely"):GetBool() then return end
    createEnemyNPC()
end)
]]