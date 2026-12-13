-- oink.industries
-- lua source: addons/mrp_billard/lua/entities/mrp_billard_table/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Table de billard"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

 
 
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	 
	 
	self:NetworkVar("Int", 0, "Version")
end

