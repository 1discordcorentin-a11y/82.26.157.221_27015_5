-- oink.industries
-- lua source: addons/mrp_medic/lua/entities/mrp_medic_brancard/shared.lua








ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Brancard"
ENT.Author    = "ModernlyRP"
ENT.Category  = "ModernlyRP"

ENT.Spawnable = false
ENT.AdminOnly = true

ENT.DoNotDuplicate = true
ENT.PhysgunDisabled = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Patient")
end

