local SIZEOF_INT = 4
local SIZEOF_SHORT = 2
local AINET_VERSION_NUMBER = 37

local function toUShort(b)
    local i = {string.byte(b, 1, SIZEOF_SHORT)}

    return i[1] + i[2] * 256
end

local function toInt(b)
    local i = {string.byte(b, 1, SIZEOF_INT)}

    i = i[1] + i[2] * 256 + i[3] * 65536 + i[4] * 16777216
    if i > 2147483647 then return i - 4294967296 end

    return i
end

local function ReadInt(f)
    return toInt(f:Read(SIZEOF_INT))
end

local function ReadUShort(f)
    return toUShort(f:Read(SIZEOF_SHORT))
end

--Types:
--1 = ?
--2 = info_nodes
--3 = playerspawns
--4 = wall climbers
function GM:ParseNodeFile()
    R8DERZ.NodesFull = {}
    R8DERZ.Nodes = {}

    R8DERZ.NodeMinS = Vector()
    R8DERZ.NodeMaxS = Vector()


    print("Parsing node file...")
    f = file.Open("maps/graphs/" .. game.GetMap() .. ".ain", "rb", "GAME")
    if not f then return end
    local ainet_ver = ReadInt(f)
    local map_ver = ReadInt(f)

    if ainet_ver ~= AINET_VERSION_NUMBER then
        MsgN("Unknown graph file")

        return
    end

    local numNodes = ReadInt(f)
    if numNodes < 0 then
        MsgN("Graph file has an unexpected amount of nodes")
        return
    end

    for i = 1, numNodes do
        local pos = Vector(f:ReadFloat(), f:ReadFloat(), f:ReadFloat())
        local yaw = f:ReadFloat()
        local flOffsets = {}

        for j = 0, NUM_HULLS - 1 do
            flOffsets[j] = f:ReadFloat()
        end

        local nodeType = f:ReadByte()
        local nodeInfo = ReadUShort(f)
        local zone = f:ReadShort()

        table.insert(R8DERZ.NodesFull, {
            pos = pos,
            yaw = yaw,
            flOffsets = flOffsets,
            nodeType = nodeType,
            nodeInfo = nodeInfo,
            zone = zone,
            links = {},
            edgeFraction = 0, -- distance to
        })

        if nodeType == 2 then
            table.insert(R8DERZ.Nodes, pos)

            R8DERZ.NodeMinS.x = math.min(R8DERZ.NodeMinS.x, pos.x)
            R8DERZ.NodeMinS.y = math.min(R8DERZ.NodeMinS.y, pos.y)
            --R8DERZ.NodeMinS.z = math.min(R8DERZ.NodeMinS.z, pos.z)

            R8DERZ.NodeMaxS.x = math.max(R8DERZ.NodeMaxS.x, pos.x)
            R8DERZ.NodeMaxS.y = math.max(R8DERZ.NodeMaxS.y, pos.y)
            --R8DERZ.NodeMaxS.z = math.max(R8DERZ.NodeMaxS.z, pos.z)
        end
    end

    -- TODO: This is not the best estimate of size
    -- Need to get a convex shape using nodes
    R8DERZ.NodegraphSize = R8DERZ.NodeMaxS:Distance(R8DERZ.NodeMinS)

    for i, node in ipairs(R8DERZ.NodesFull) do
        local dx = node.pos.x > 0 and (node.pos.x / R8DERZ.NodeMaxS.x) or (node.pos.x / R8DERZ.NodeMinS.x)
        local dy = node.pos.y > 0 and (node.pos.y / R8DERZ.NodeMaxS.y) or (node.pos.y / R8DERZ.NodeMinS.y)
        node.edgeFraction = math.max(dx, dy)
    end

    local numLinks = ReadInt(f)
    if numLinks < 0 then
        MsgN("Graph file has an unexpected amount of links")
        return
    end

    for i = 1, numLinks do
        local srcId = f:ReadShort()
        local destId = f:ReadShort()
        local moves = {}

        for j = 0, NUM_HULLS - 1 do
            moves[j] = f:ReadByte()
        end

        R8DERZ.NodesFull[srcId + 1].links[destId + 1] = moves
    end

    f:Close()
end

function GM:GetNodePositionsByThreshold(innerThreshold, outerThreshold)
    innerThreshold = innerThreshold or 0
    outerThreshold = outerThreshold or 1
    local pos = {}
    for i, node in ipairs(R8DERZ.NodesFull) do
        if node.nodeType == 2 and node.edgeFraction >= innerThreshold and node.edgeFraction <= outerThreshold then
            table.insert(pos, node.pos)
        end
    end
    return pos
end