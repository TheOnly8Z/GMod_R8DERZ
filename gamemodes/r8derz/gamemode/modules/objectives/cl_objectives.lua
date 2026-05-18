R8DERZ.ActiveObjectives = R8DERZ.ActiveObjectives or {}

local function read_objective(full)
    local tbl = {}
    if full then
        tbl.ShortName = net.ReadString()
        tbl.Primary = net.ReadBool()
        tbl.Entity = net.ReadEntity()
    end
    tbl.Discovered = net.ReadBool()
    tbl.Completed = net.ReadBool()
    tbl.Stage = net.ReadUInt(4)
    tbl.Progress = net.ReadFloat()

    return tbl
end

net.Receive("r8_objective_sync_all", function()
    R8DERZ.ActiveObjectives = {}
    for i = 1, net.ReadUInt(4) do
        R8DERZ.ActiveObjectives[i] = read_objective(true)
    end
end)

net.Receive("r8_objective_sync", function()
    local i = net.ReadUInt(4)
    local full = net.ReadBool()
    R8DERZ.ActiveObjectives[i] = read_objective(full)
end)