-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_balise/shared.lua







ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Balisage de police"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "Agent")    
end

