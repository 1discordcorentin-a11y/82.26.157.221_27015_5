-- oink.industries
-- lua source: addons/mrp_gunshop/lua/entities/mrp_gunshop_case/shared.lua














ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Caisse d'accessoires"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"

ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Stock")
	self:NetworkVar("String", 0, "DealerName")
end

