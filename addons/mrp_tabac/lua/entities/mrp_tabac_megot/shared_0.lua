-- oink.industries
-- lua source: addons/mrp_tabac/lua/entities/mrp_tabac_megot/shared.lua







ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mégot"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	 
	self:NetworkVar("Int", 0, "BurnBody")
	self:NetworkVar("Entity", 0, "Thrower")
	self:NetworkVar("Float", 0, "ThrownAt")
end

