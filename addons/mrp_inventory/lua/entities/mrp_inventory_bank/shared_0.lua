-- oink.industries
-- lua source: addons/mrp_inventory/lua/entities/mrp_inventory_bank/shared.lua













ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Coffre de banque"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"

 
 
 
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "BankTitle")
end

