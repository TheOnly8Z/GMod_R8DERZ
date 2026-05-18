util.AddNetworkString("r8_objective_sync")
util.AddNetworkString("r8_objective_sync_all")

local function node(i)
    return R8DERZ.NodesFull[i]
end

local mins = Vector(-16, -16, 16)
local maxs = Vector(16, 16, 72)
local maxDepth = 5

-- Returns a group of nodes that are within a certain distance of rootPos and has line of sight to it
local function getNodeGroup(rootPos, curIndex, thresholdSqr, sumPos, traversed, nodeGroup, depth)
    traversed = traversed or {}
    nodeGroup = nodeGroup or {}
    depth = depth or 0
    sumPos = sumPos or Vector()
    centerPos = #nodeGroup > 1 and (sumPos / #nodeGroup) or rootPos

    local curNode = node(curIndex)

    traversed[curIndex] = true

    if curNode.pos:DistToSqr(centerPos) > thresholdSqr then
        return nodeGroup
    end

    local tr = util.TraceHull({
        start = curNode.pos,
        endpos = centerPos,
        mins = mins,
        maxs = maxs,
        mask = MASK_PLAYERSOLID_BRUSHONLY,
    })
    if tr.Fraction < 1 then
        return nodeGroup
    end

    table.insert(nodeGroup, curIndex)
    sumPos = sumPos + curNode.pos

    if depth < maxDepth then
        for i, _ in pairs(curNode.links or {}) do
            if traversed[i] then continue end
            getNodeGroup(rootPos, i, thresholdSqr, sumPos, traversed, nodeGroup, depth + 1)
        end
    end

    return nodeGroup
end

local angles = 10
local slice = 360 / angles
local maxDist = 32768
function GM:CalculateClearance(pos)
    local clearance = 0
    for i = 1, angles do
        local ang = i * slice
        local dir = Vector(math.cos(math.rad(ang)), math.sin(math.rad(ang)), 0)
        local tr = util.TraceHull({
            start = pos,
            endpos = pos + dir * maxDist,
            mins = mins,
            maxs = maxs,
            mask = MASK_PLAYERSOLID_BRUSHONLY,
        })

        debugoverlay.Line(pos, tr.HitPos, 3, color_white, true)

        local r = tr.Fraction * maxDist
        clearance = clearance + r * (1 / angles)
    end

    return clearance
end

function GM:InitializeObjectives()

    R8DERZ.ActiveObjectives = {}

    local mapType = self:GetMapType()

    -- determine how many main/side objectives there are
    local mainObjAmount = 1
    local sideObjAmount = 0

    local objPoolMain = {}
    local objPoolSide = {}

    for shortname, objTbl in pairs(R8DERZ.Objectives) do
        if bit.bor(OBJ.MapTypePrimary or 0, mapType) == mapType then
            table.insert(objPoolMain, shortname)
        end

        if bit.bor(OBJ.MapTypeSecondary or 0, mapType) == mapType then
            table.insert(objPoolSide, shortname)
        end
    end

    if #objPoolMain < mainObjAmount then
        error("Insufficient primary objectives found for required amount " .. mainObjAmount .. "!")
    end
    if #objPoolSide < sideObjAmount then
        error("Insufficient secondary objectives found for required amount " .. sideObjAmount .. "!")
    end

    local posList = self:GetNodePositionsByThreshold(0, 0.75)
    local minDistance = R8DERZ.NodegraphSize * 0.15

    for n = 1, mainObjAmount + sideObjAmount do
        local primary = n <= mainObjAmount
        local objName = primary and objPoolMain[math.random(1, #objPoolMain)] or objPoolSide[math.random(1, #objPoolSide)]
        local objTbl = R8DERZ.Objectives[objName]

        if not objTbl then
            error("Invalid objective name " .. objName .. "!\n")
        end

        -- if a primary objective is selected, it cannot also be a secondary objective
        table.RemoveByValue(objPoolMain, objName)
        table.RemoveByValue(objPoolSide, objName)

        R8DERZ.ActiveObjectives[n] = {
            ID = n,
            ShortName = objName,
            Primary = primary,
            Discovered = false,
            Completed = false,
            Stage = 0,
            Progress = 0,
            Entity = nil,

            -- used to indicate a sync is needed
            Dirty = false,
        }

        if objTbl.EntityClass then
            local objPos
            for attempt = 1, math.min(#posList - 1, 30) do
                local i = math.random(1, #posList)
                table.remove(posList, i)

                if attempt <= 10 and (posList[i]:Distance(R8DERZ.SpawnPos) <= minDistance or posList[i]:Distance(R8DERZ.ExtractPos) <= minDistance) then
                    continue
                end

                if self:CalculateClearance(posList[i]) >= objTbl.ClearanceRadius then
                    objPos = posList[i]
                    break
                end
            end

            if not objPos then
                ErrorNoHalt("panic! couldn't find valid obj pos!")
                objPos = posList[math.random(1, #posList)]
            end

            local objEntity = ents.Create(objTbl.EntityClass)
            if IsValid(objEntity) then
                objEntity:SetPos(objPos)
                objEntity:SetObjectiveIndex(n)
                objEntity:Spawn()
                objEntity:Activate()
                R8DERZ.ActiveObjectives[n].Entity = objEntity

                if isfunction(objTbl.PostMainEntitySpawn) then
                    objTbl:PostMainEntitySpawn(objEntity, R8DERZ.ActiveObjectives[n])
                end

                print("placed objective entity " .. objTbl.EntityClass .. " at " .. tostring(objPos))
            else
                ErrorNoHalt("panic! couldn't create objective entity!")
            end
        end

        if isfunction(objTbl.Initialize) then
            objTbl:Initialize(data)
        end
    end

    self:SyncAllObjectives()

    PrintTable(R8DERZ.ActiveObjectives)
end

function GM:InitializeSpawns()

    R8DERZ.SpawnPos = nil
    R8DERZ.ExtractPos = nil

    local posList = self:GetNodePositionsByThreshold(0.667, 1)
    local posListExit = self:GetNodePositionsByThreshold(0.5, 1)
    local clearanceTarget = Lerp(self:InverseLerp(R8DERZ.RoundPlayerCount, 1, 16), 64, 256)

    local extractMinDistance = R8DERZ.NodegraphSize * 0.3333

    for attempt = 1, math.min(#posList - 1, 30) do
        local i = math.random(1, #posList)
        table.remove(posList, i)

        if self:CalculateClearance(posList[i]) >= clearanceTarget then
            R8DERZ.SpawnPos = posList[i]
            break
        end
    end

    if R8DERZ.SpawnPos == nil then
        ErrorNoHalt("panic! couldn't find valid spawn pos!")
        R8DERZ.SpawnPos = posList[math.random(1, #posList)]
    end

    for attempt = 1, math.min(#posListExit - 1, 30) do
        local i = math.random(1, #posListExit)
        table.remove(posListExit, i)

        if posListExit[i]:Distance2D(R8DERZ.SpawnPos) >= extractMinDistance
                and self:CalculateClearance(posListExit[i]) >= clearanceTarget then
            R8DERZ.ExtractPos = posListExit[i]
            break
        end
    end

    if R8DERZ.ExtractPos == nil then
        ErrorNoHalt("panic! couldn't find valid extract pos!")
        R8DERZ.SpawnPos = posListExit[math.random(1, #posListExit)]
    end

end

function GM:ThinkObjectives()
    if not GAMEMODE:IsRoundActive() then return end

    for i, obj in ipairs(R8DERZ.ActiveObjectives) do
        if obj.Dirty then
            self:SyncObjective(i)
        end

        local objTbl = R8DERZ.Objectives[obj.ShortName]

        if obj.Discovered and not obj.Completed and isfunction(objTbl.Think) then
            objTbl:Think(obj)
        end
    end
end

local function write_objective(tbl, full)
    if full then
        net.WriteString(tbl.ShortName)
        net.WriteBool(tbl.Primary)
        net.WriteEntity(tbl.Entity)
    end
    net.WriteBool(tbl.Discovered)
    net.WriteBool(tbl.Completed)
    net.WriteUInt(tbl.Stage, 4)
    net.WriteFloat(tbl.Progress)
end

function GM:SyncAllObjectives(ply)
    net.Start("r8_objective_sync_all")
        net.WriteUInt(#R8DERZ.ActiveObjectives, 4)
        for i = 1, #R8DERZ.ActiveObjectives do
            write_objective(R8DERZ.ActiveObjectives[i], true)
        end
    if ply then
        net.Send(ply)
    else
        net.Broadcast()
    end
end

function GM:SyncObjective(i, ply, full)
    net.Start("r8_objective_sync")
        net.WriteUInt(i, 4)
        net.WriteBool(full)
        write_objective(R8DERZ.ActiveObjectives[i], full)
    if ply then
        net.Send(ply)
    else
        net.Broadcast()
        R8DERZ.ActiveObjectives[i].Dirty = false
    end
end