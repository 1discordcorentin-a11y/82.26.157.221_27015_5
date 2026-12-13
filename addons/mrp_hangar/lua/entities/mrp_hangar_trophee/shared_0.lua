-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_trophee/shared.lua






ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mur des trophées"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Kind")
	self:NetworkVar("String", 1, "Text")
	self:NetworkVar("Int", 0, "Index")
	self:NetworkVar("Int", 1, "Date")
	self:NetworkVar("Bool", 0, "Acquired")
end

function ENT:CanTool() return false end
function ENT:CanProperty() return false end

