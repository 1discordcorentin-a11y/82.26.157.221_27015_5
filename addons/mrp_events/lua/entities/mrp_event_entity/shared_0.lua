-- oink.industries
-- lua source: addons/mrp_events/lua/entities/mrp_event_entity/shared.lua




















ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Événement ModernlyRP"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"

ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "EventID")
	self:NetworkVar("Int", 1, "Tone")
	self:NetworkVar("Int", 2, "Life")
	self:NetworkVar("Int", 3, "MaxLife")

	self:NetworkVar("String", 0, "PlateTitle")
	self:NetworkVar("String", 1, "PlateSub")
	self:NetworkVar("String", 2, "PlateIcon")

	self:NetworkVar("Float", 0, "SearchTime")
	self:NetworkVar("Float", 1, "SearchStart")
	self:NetworkVar("Float", 2, "SearchEnd")
	self:NetworkVar("Float", 3, "DespawnAt")

	self:NetworkVar("Bool", 0, "CanUse")
	self:NetworkVar("Bool", 1, "CanBreak")
	self:NetworkVar("Bool", 2, "CanTouch")

	self:NetworkVar("Entity", 0, "Searcher")
end

 
function ENT:SearchFraction()
	if not IsValid(self:GetSearcher()) then return 0 end

	local start, finish = self:GetSearchStart(), self:GetSearchEnd()

	if finish <= start then return 1 end

	return math.Clamp((CurTime() - start) / (finish - start), 0, 1)
end

 
function ENT:LifeFraction()
	local max = self:GetMaxLife()

	if max <= 0 then return 1 end

	return math.Clamp(self:GetLife() / max, 0, 1)
end

 
function ENT:Remaining()
	local at = self:GetDespawnAt()

	if at <= 0 then return nil end

	return math.max(0, at - CurTime())
end









function ENT:EntityDamage()
	return true
end

