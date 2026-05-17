-- Pretty name
OBJ.PrintName = "Activate Generator"

-- Instructions per stage, starting from 0
OBJ.PrintInstructions = {
    [0] = "Turn on the generator",
    [1] = "Defend the generator",
    [2] = "Restart the generator", -- goes to this stage randomly requiring interaction
}

-- The objective entity's class to spawn.
OBJ.EntityClass = "r8_obj_generator"

-----------------------------------------------------------
-- Spawn Rules
-----------------------------------------------------------

-- Map types on which this can be a primary objective
OBJ.MapTypePrimary = R8DERZ.MAPTYPE_SMALL

-- Map types on which this can be a secondary objective
OBJ.MapTypeSecondary = R8DERZ.MAPTYPE_MEDIUM + R8DERZ.MAPTYPE_LARGE

-- Objective entity must have at least this much floor space
OBJ.ClearanceRadius = 512

-----------------------------------------------------------
-- Logic
-----------------------------------------------------------
--[[
Available properties:

data.ID          - integer, index of this objective for networking
data.Entity      - entity, reference to main obj. entity
data.Primary     - boolean, set for primary objectives
data.Discovered  - boolean, set when objective is first approached
data.Completed   - boolean, set when objective is fully complete
data.Stage       - integer, current objective stage
]]

-- Called once after main objective entity is spawned, so related entities can be added
-- TODO implement
function OBJ:PostMainEntitySpawn() end

-- Called once when objective is interacted for the first time
function OBJ:OnAwake(data)

end

-- Called once when objective is completed
function OBJ:OnComplete(data)

end

-- Called per tick while objective is awake (interacted for the first time) and not completed
function OBJ:Think(data)

end
