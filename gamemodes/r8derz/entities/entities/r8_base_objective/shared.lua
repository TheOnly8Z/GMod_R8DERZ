ENT.PrintName = "Base Objective"
ENT.Type = "anim"
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = "models/Combine_Helicopter/helicopter_bomb01.mdl"

ENT.Radius = 512
ENT.RadiusRequirePlayer = true
ENT.RadiusRequireNoEnemy = true

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Activated")
    self:NetworkVar("Bool", 1, "Completed")

    self:NetworkVar("Int", 0, "Stage")
    self:NetworkVar("Float", 0, "Progress")
end

function ENT:CheckRadius()

end
