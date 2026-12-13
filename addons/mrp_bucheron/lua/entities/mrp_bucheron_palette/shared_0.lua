-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_palette/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Palette"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.MRPBucheronKind = "pallet"






function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Product")
	self:NetworkVar("Int", 1, "Units")
	self:NetworkVar("Float", 0, "Quality")
	self:NetworkVar("Entity", 0, "Strapped")
end

