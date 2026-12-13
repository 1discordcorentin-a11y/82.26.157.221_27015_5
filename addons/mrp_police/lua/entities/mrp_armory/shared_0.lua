-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_armory/shared.lua














ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Armurerie de la police"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true

ENT.STATE_CLOSED = 0
ENT.STATE_HOLDUP = 1
ENT.STATE_FORCED = 2

 
 
ENT.NW_PROFILE = "MRPArmoryProfile"

function ENT:SetupDataTables()
	self:NetworkVar("Int",    0, "State")
	self:NetworkVar("Int",    1, "SpotID")
	self:NetworkVar("Float",  0, "StateUntil")
	self:NetworkVar("Float",  1, "CooldownUntil")
	self:NetworkVar("Float",  2, "StateStart")
	self:NetworkVar("String", 0, "Label")
	self:NetworkVar("Entity", 0, "Robber")
	self:NetworkVar("Int",    2, "Bags")
end

