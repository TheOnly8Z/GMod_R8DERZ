AddCSLuaFile()

SWEP.PrintName          = "Cruise Missile Marker"
SWEP.Slot               = 5

SWEP.Base = "r8_marker_base"

function SWEP:MarkTarget(pos)
    R8DERZ:SpawnCruiseMissilePlane(pos, self:GetOwner())
end