-- oink.industries
-- lua source: addons/mrp_gold/lua/entities/mrp_gold_pile/shared.lua
ENT.Type      = "anim"
ENT.Base      = "base_entity"
ENT.PrintName = "Tas de Gold"
ENT.Category  = "ModernlyRP"
ENT.Spawnable = false













function ENT:SetupDataTables()
	self:NetworkVar("Float",  0, "MontantUG")   
	self:NetworkVar("String", 0, "TasID")
end

