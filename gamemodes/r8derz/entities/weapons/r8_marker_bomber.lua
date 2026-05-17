AddCSLuaFile()

SWEP.PrintName          = "Bunker Buster Marker"
SWEP.Slot               = 5

SWEP.Base = "r8_marker_base"

function SWEP:MarkTarget(pos)
    R8DERZ:SpawnBunkerBusterPlane(self:GetOwner(), pos)
end