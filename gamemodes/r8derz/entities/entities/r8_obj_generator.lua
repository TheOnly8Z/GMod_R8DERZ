AddCSLuaFile()

ENT.Base = "r8_base_objective"

ENT.PrintName = "Objective Generator"
ENT.Type = "anim"
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = "models/props_mining/diesel_generator.mdl"

ENT.Radius = 512
ENT.RadiusRequirePlayer = true
ENT.RadiusRequireNoEnemy = true

ENT.TickProgress = true
ENT.ProgressTickRate = 1 / 60

function ENT:OnProgressFilled()
    self:SetCompleted(true)
    self:SetStage(3)
end

function ENT:Use(activator, caller)
    if not self:GetCompleted() and (self:GetStage() == 0 or self:GetStage() == 2) then
        self:SetStage(1)
    end
end

function ENT:ShouldTickProgress()
    return self:GetDiscovered() and not self:GetCompleted() and self:GetStage() == 1
end