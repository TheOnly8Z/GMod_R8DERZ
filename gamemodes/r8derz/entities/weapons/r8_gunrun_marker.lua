AddCSLuaFile()

SWEP.PrintName          = "Gun Run Marker"
SWEP.Slot               = 5

SWEP.Base = "r8_marker_base"

function SWEP:MarkTarget(pos)
    R8DERZ:SpawnGunRunPlane(self:GetOwner(), pos)
end