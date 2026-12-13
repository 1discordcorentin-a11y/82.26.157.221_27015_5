-- oink.industries
-- lua source: addons/mrp_permis/lua/entities/mrp_permis_pc/shared.lua








ENT.Type      = "anim"
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Ordinateur d'auto-école"
ENT.Author    = "ModernlyRP"
ENT.Category  = "ModernlyRP"

ENT.Spawnable     = false
ENT.AdminSpawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	 
	 
	self:NetworkVar("Int", 0, "SpotID")
end

