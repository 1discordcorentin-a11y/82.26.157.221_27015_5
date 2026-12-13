-- oink.industries
-- lua source: addons/mrp_combat/lua/entities/mrp_octogone_porte/shared.lua









ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Porte de l'octogone"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

 
ENT.RenderGroup = RENDERGROUP_BOTH

 
 
ENT.DisableDuplicator = true
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Open")
	self:NetworkVar("Bool", 1, "Locked")
	self:NetworkVar("Entity", 0, "Octogone")
end

