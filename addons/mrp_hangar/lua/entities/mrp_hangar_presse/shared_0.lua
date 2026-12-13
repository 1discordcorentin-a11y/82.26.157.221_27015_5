-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_presse/shared.lua









ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Presse du hangar"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Running")
end

 
function ENT:GetPlayerColor()
	return self:GetNW2Vector("MRPGangColor", Vector(0.93, 0.42, 0.32))
end

function ENT:CanTool() return false end
function ENT:CanProperty() return false end

