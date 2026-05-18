AddCSLuaFile()

ENT.PrintName = "Base Objective"

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.RenderGroup = RENDERGROUP_BOTH
ENT.Model = "models/Combine_Helicopter/helicopter_bomb01.mdl"

ENT.Radius = 512
ENT.RadiusRequirePlayer = true
ENT.RadiusRequireNoEnemy = true

ENT.TickProgress = false
ENT.ProgressTickRate = 1 / 60

function ENT:GetProgressTickRate()
    return self.ProgressTickRate
end

local function sync_objective(ent, name, old, new)
    local obj = R8DERZ.ActiveObjectives[ent:GetObjectiveIndex()]
    if obj and obj.Entity == ent then
        obj[name] = new
        obj.Dirty = true

        if new and (name == "Discovered" or name == "Completed") then
            local objTbl = R8DERZ.Objectives[obj.ShortName]
            if name == "Discovered" and isfunction(objTbl.OnDiscover) then
                objTbl:OnDiscover(obj)
            elseif name == "Completed" and isfunction(objTbl.OnComplete) then
                objTbl:OnComplete(obj)
            end
        end
    end
end

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "Discovered")
    self:NetworkVar("Bool", 1, "Completed")

    self:NetworkVar("Int", 0, "ObjectiveIndex")
    self:NetworkVar("Int", 1, "Stage")
    self:NetworkVar("Float", 0, "Progress")

    if SERVER then
        self:NetworkVarNotify("Discovered", sync_objective)
        self:NetworkVarNotify("Completed", sync_objective)
        self:NetworkVarNotify("Stage", sync_objective)
        self:NetworkVarNotify("Progress", sync_objective)
    end
end

function ENT:CheckRadius()
    local has_player = false
    local has_enemy = false
    for _, ent in ipairs(ents.FindInSphere(self:GetPos(), self.Radius)) do
        if ent:IsPlayer() and ent:Team() == TEAM_RAIDERS and ent:Alive() then
            has_player = true
        end
        -- TODO: Some way to ensure the NPC is hostile
        if ent:IsNPC() and ent:Health() >= 0 then
            has_enemy = true
        end
        if has_enemy and has_player then break end
    end

    if self.RadiusRequirePlayer and not has_player then return false end
    if self.RadiusRequireNoEnemy and has_enemy then return false end

    return true
end

function ENT:ShouldTickProgress()
    return self:GetDiscovered() and not self:GetCompleted() and self:GetStage() ~= 0
end

function ENT:GetObjectiveData()
    return R8DERZ.ActiveObjectives[self:GetObjectiveIndex()]
end

function ENT:GetObjectiveTable()
    return R8DERZ.Objectives[(R8DERZ.ActiveObjectives[self:GetObjectiveIndex()] or {}).ShortName or {}]
end

ENT.ThinkInterval = 0.5

if SERVER then

    util.AddNetworkString("r8_objective_discovered")

    net.Receive("r8_objective_discovered", function(len, ply)
        local ent = net.ReadEntity()
        if ply:Team() == TEAM_RAIDERS and ply:Alive()
                and IsValid(ent) and scripted_ents.IsBasedOn(ent:GetClass(), "r8_base_objective")
                and not ent:GetDiscovered() then
            print(tostring(ply) .. " discovered objective " .. tostring(ent))
            ent:SetDiscovered(true)
        end
    end)

    function ENT:OnProgressFilled()
    end

    function ENT:Initialize()
        self:SetModel(self.Model)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
    end

    function ENT:UpdateTransmitState()
        if self:GetDiscovered() then
            return TRANSMIT_ALWAYS
        end

        return TRANSMIT_PVS
    end

    function ENT:Think()
        if self.TickProgress and self:ShouldTickProgress() and self:CheckRadius() then
            self:SetProgress(math.Clamp(self:GetProgress() + self:GetProgressTickRate() * self.ThinkInterval, 0, 1))
            if self:GetProgress() >= 1 then
                self:OnProgressFilled()
            end
        end

        self:NextThink(CurTime() + self.ThinkInterval)
        return true
    end

elseif CLIENT then
    function ENT:Draw(flags)
        self:DrawModel(flags)
    end

    function ENT:Initialize()
        self:SetModel(self.Model)
    end

    function ENT:Think()
        local ply = LocalPlayer()
        if not self:GetDiscovered() and not self.Discovered and ply:Team() == TEAM_RAIDERS and ply:Alive() then
            local d = ply:GetPos():Distance(self:GetPos())

            if d <= 128 then
                self.Discovered = true
            elseif d <= self.Radius then
                local tr = util.TraceLine({
                    start = ply:EyePos(),
                    endpos = self:WorldSpaceCenter(),
                    mask = MASK_OPAQUE,
                    filter = ply,
                })
                print(tr.Entity)
                if tr.Entity == self or tr.Fraction == 1 then
                    self.Discovered = true
                end
            end

            if self.Discovered then
                print("Discovering objective " .. tostring(self))
                net.Start("r8_objective_discovered")
                    net.WriteEntity(self)
                net.SendToServer()
            end

            self:SetNextClientThink(CurTime() + self.ThinkInterval)
            return true
        end
    end
end