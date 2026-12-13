-- oink.industries
-- lua source: addons/mrp_gunshop/lua/entities/mrp_gunshop_armor/shared.lua












ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Gilet pare-balles"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"

ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Points")
	self:NetworkVar("String", 0, "ArmorName")
	self:NetworkVar("Entity", 0, "owning_ent")
end

