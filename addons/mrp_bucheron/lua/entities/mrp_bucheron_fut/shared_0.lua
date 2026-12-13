-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_fut/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fût"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.MRPBucheronKind = "trunk"







function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Kind")
	self:NetworkVar("Int", 1, "Logs")
	self:NetworkVar("Float", 0, "Quality")
	self:NetworkVar("Float", 1, "Buck")        
	self:NetworkVar("Float", 2, "LastCut")
	self:NetworkVar("Entity", 0, "Strapped")
end

