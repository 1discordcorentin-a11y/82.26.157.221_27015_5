-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_police_drone/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Drone de police"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Operator")
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "DroneHealth")
	 
	 
	self:NetworkVar("Float", 0, "Signal")
	self:NetworkVar("Float", 1, "Battery")
	 
	self:NetworkVar("Float", 2, "Latency")
	 
	self:NetworkVar("Float", 3, "LostSince")
	 
	 
	self:NetworkVar("Float", 4, "Jam")
end









function ENT:EntityDamage()
	return true
end

