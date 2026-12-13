-- oink.industries
-- lua source: addons/mrp_bucheron/lua/entities/mrp_bucheron_grume/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Grume"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPBucheronKind = "log"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Kind")
	self:NetworkVar("Float", 0, "Quality")
end

