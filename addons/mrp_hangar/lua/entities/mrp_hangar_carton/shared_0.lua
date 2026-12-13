-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_carton/shared.lua






ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Carton de cigarettes"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Count")
	self:NetworkVar("Float", 0, "ExpireAt")
end

function ENT:CanTool() return false end
function ENT:CanProperty() return false end

