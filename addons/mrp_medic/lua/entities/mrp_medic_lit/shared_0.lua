-- oink.industries
-- lua source: addons/mrp_medic/lua/entities/mrp_medic_lit/shared.lua









ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Lit d'hôpital"
ENT.Author    = "ModernlyRP"
ENT.Category  = "ModernlyRP"

ENT.Spawnable = true
ENT.AdminOnly = true

ENT.DoNotDuplicate = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Patient")
	self:NetworkVar("Float", 0, "Fin")
	self:NetworkVar("Float", 1, "Duree")
end

