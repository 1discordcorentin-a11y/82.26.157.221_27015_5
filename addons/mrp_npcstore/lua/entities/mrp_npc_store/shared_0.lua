-- oink.industries
-- lua source: addons/mrp_npcstore/lua/entities/mrp_npc_store/shared.lua

















ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Épicier"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"

ENT.Spawnable = false
ENT.AdminOnly = true

 
 
ENT.AutomaticFrameAdvance = true

 
 
ENT.STATE_OPEN   = 0    
ENT.STATE_ROBBED = 1    
ENT.STATE_CLOSED = 2    

 
 
 
ENT.NO_HOURS = -1

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "StoreState")
	self:NetworkVar("Float", 0, "StateStart")
	self:NetworkVar("Float", 1, "StateEnd")
	self:NetworkVar("Float", 2, "OpenFrom")
	self:NetworkVar("Float", 3, "OpenTo")
	self:NetworkVar("String", 0, "StoreTitle")
	self:NetworkVar("Entity", 0, "Robber")
end

 
function ENT:StateFraction()
	local start, finish = self:GetStateStart(), self:GetStateEnd()

	if finish <= start then return 1 end

	return math.Clamp((CurTime() - start) / (finish - start), 0, 1)
end

 
function ENT:StateRemaining()
	return math.max(0, self:GetStateEnd() - CurTime())
end

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
function ENT:OpeningHours()
	 
	 
	 
	if MRP_NPCStore.HoursEnabled and not MRP_NPCStore.HoursEnabled() then
		return nil, nil
	end

	local from, to = self:GetOpenFrom(), self:GetOpenTo()

	if from >= 0 and to >= 0 then return from, to end

	if not MRP_NPCStore.DefaultHours then return nil, nil end

	return MRP_NPCStore.DefaultHours()
end

 
function ENT:HasOwnHours()
	return self:GetOpenFrom() >= 0 and self:GetOpenTo() >= 0
end

 
 
 
 
 
 
function ENT:IsOpenHours()
	if not MRP.Time or not isfunction(MRP.Time.IsOpenNow) then return true end

	return MRP.Time.IsOpenNow(self:OpeningHours())
end

 
function ENT:HoursLabel()
	if not MRP.Time or not isfunction(MRP.Time.RangeLabel) then return nil end

	return MRP.Time.RangeLabel(self:OpeningHours())
end

 
function ENT:OpensAtLabel()
	if not MRP.Time or not isfunction(MRP.Time.Clock) then return nil end

	local from, to = self:OpeningHours()

	if from == nil or to == nil or from == to then return nil end

	return MRP.Time.Clock(from)
end

 
function ENT:IsOpen()
	return self:GetStoreState() == self.STATE_OPEN and self:IsOpenHours()
end

