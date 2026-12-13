-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/entities/mrp_fentanyl_station/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Appareil de laboratoire"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.MRPFentanylStation = true

















function ENT:SetupDataTables()
	 
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "AnimEnt")       
	self:NetworkVar("Entity", 2, "Held")          

	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Dose")
	self:NetworkVar("Int", 2, "AnimKind")         
	self:NetworkVar("Int", 3, "Prec")             
	self:NetworkVar("Int", 4, "Solv")             
	self:NetworkVar("Int", 5, "AnimSlot")         

	self:NetworkVar("Float", 0, "StateStart")
	self:NetworkVar("Float", 1, "StateEnd")
	self:NetworkVar("Float", 2, "Quality")
	self:NetworkVar("Float", 3, "AnimStart")
	self:NetworkVar("Float", 4, "AnimEnd")
	 
	self:NetworkVar("Float", 5, "SlotStart1")
	self:NetworkVar("Float", 6, "SlotEnd1")
	self:NetworkVar("Float", 7, "SlotStart2")
	self:NetworkVar("Float", 8, "SlotEnd2")
	self:NetworkVar("Float", 9, "SlotStart3")
	self:NetworkVar("Float", 10, "SlotEnd3")

	self:NetworkVar("Bool", 0, "LoadA")
	self:NetworkVar("Bool", 1, "LoadB")
	self:NetworkVar("Bool", 2, "Hooded")
	self:NetworkVar("Bool", 3, "On")
end

 
function ENT:StepProgress()
	local a, b = self:GetStateStart(), self:GetStateEnd()
	if b <= a then return nil end
	return math.Clamp((CurTime() - a) / (b - a), 0, 1)
end

 
function ENT:AnimProgress()
	if self:GetAnimKind() == 0 then return nil end
	local a, b = self:GetAnimStart(), self:GetAnimEnd()
	if b <= a then return 1 end
	return math.Clamp((CurTime() - a) / (b - a), 0, 1)
end

function ENT:IsBusy()
	return self:GetAnimKind() ~= 0
end

ENT.SLOT_FREE = 0
ENT.SLOT_RUN  = 1
ENT.SLOT_DONE = 2

 
function ENT:SlotState(i)
	local a, b = self["GetSlotStart" .. i](self), self["GetSlotEnd" .. i](self)
	if b <= 0 then return self.SLOT_FREE, 0 end
	if CurTime() >= b then return self.SLOT_DONE, 1 end
	return self.SLOT_RUN, math.Clamp((CurTime() - a) / math.max(0.01, b - a), 0, 1)
end

function ENT:SetSlot(i, start, finish)
	self["SetSlotStart" .. i](self, start)
	self["SetSlotEnd" .. i](self, finish)
end

 
function ENT:SlotCounts()
	local c = { [0] = 0, 0, 0 }
	for i = 1, (MRP_Fentanyl.DryerSlots or 3) do
		local st = self:SlotState(i)
		c[st] = c[st] + 1
	end
	return c[self.SLOT_FREE], c[self.SLOT_RUN], c[self.SLOT_DONE]
end

