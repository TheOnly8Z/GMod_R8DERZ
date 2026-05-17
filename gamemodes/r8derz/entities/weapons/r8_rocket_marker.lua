AddCSLuaFile()

SWEP.PrintName          = "CAS Bomber Marker"
SWEP.Slot               = 5

SWEP.Base = "r8_marker_base"

function SWEP:MarkTarget(pos)
    R8DERZ:SpawnAttackerPlane(self:GetOwner(), pos)
end