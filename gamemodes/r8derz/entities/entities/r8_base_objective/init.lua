AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:Initialize()
    self:SetModel(self.Model)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
end

function ENT:UpdateTransmitState()
    if self:GetActivated() then
        return TRANSMIT_ALWAYS
    end

    return TRANSMIT_PVS
end