-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_arbre/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Arbre"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.MRPBucheronKind = "tree"
ENT.PhysgunDisabled = true







function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Kind")
	self:NetworkVar("Int", 1, "State")
	self:NetworkVar("Float", 0, "Progress")
	self:NetworkVar("Float", 1, "Quality")
	self:NetworkVar("Float", 2, "Seed")
	self:NetworkVar("Float", 3, "StateStart")
	self:NetworkVar("Float", 4, "StateEnd")
	self:NetworkVar("Float", 5, "FallYaw")
	self:NetworkVar("Float", 6, "LastCut")
	self:NetworkVar("Entity", 0, "Cutter")
end

