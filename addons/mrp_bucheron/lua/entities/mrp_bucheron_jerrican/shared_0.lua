-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_jerrican/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Jerrican d'essence"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPBucheronKind = "jerrican"

 
 
function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Fuel")
end

