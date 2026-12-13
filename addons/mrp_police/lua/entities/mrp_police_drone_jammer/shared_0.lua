-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_police_drone_jammer/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Brouilleur de drone"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	 
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Bool", 0, "Active")
	 
	self:NetworkVar("Float", 0, "Charge")
end









function ENT:EntityDamage()
	return true
end

