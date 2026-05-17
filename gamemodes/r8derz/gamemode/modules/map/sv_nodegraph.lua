R8DERZ.Nodes = nil
R8DERZ.GroundNodeVectors = nil

-- local defaultrels = {"ww_frag_thrown D_FR 99", "ww_stun_thrown D_FR 99"}

local SIZEOF_INT = 4
local SIZEOF_SHORT = 2
local AINET_VERSION_NUMBER = 37

local mindist = 2000 * 2000
local maxdist = math.huge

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
    R8DERZ.Nodes = {}
    R8DERZ.NodeLinks = {}
    R8DERZ.GroundNodeVectors = {}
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

        for j = 1, NUM_HULLS do
            flOffsets[j] = f:ReadFloat()
        end

        local nodeType = f:ReadByte()
        local nodeInfo = ReadUShort(f)
        local zone = f:ReadShort()

        table.insert(R8DERZ.Nodes, {
            pos = pos,
            yaw = yaw,
            flOffsets = flOffsets,
            nodeType = nodeType,
            nodeInfo = nodeInfo,
            zone = zone,
            links = {},
        })

        if nodeType == 2 then
            table.insert(R8DERZ.GroundNodeVectors, pos)
        end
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

        for j = 1, NUM_HULLS do
            moves[j] = f:ReadByte()
        end

        table.insert(R8DERZ.NodeLinks, moves)
        R8DERZ.Nodes[srcId + 1].links[destId + 1] = moves
    end

    f:Close()
end

hook.Add("InitPostEntity", "R8DERZ_Nodegraph", function()
    GAMEMODE:ParseNodeFile()
end)