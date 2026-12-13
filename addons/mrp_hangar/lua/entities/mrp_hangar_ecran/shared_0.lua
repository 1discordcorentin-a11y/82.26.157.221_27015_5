-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_ecran/shared.lua








ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Pupitre de l'imprimante"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

 
 
function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Tier")
	self:NetworkVar("Int", 1, "State")
	self:NetworkVar("Int", 2, "Rate")      
	self:NetworkVar("Int", 3, "Day")       
	self:NetworkVar("Int", 4, "Active")    
	self:NetworkVar("Int", 5, "CapLeft")   
	self:NetworkVar("Float", 0, "NextPay")
end

 
function ENT:GetPlayerColor()
	return self:GetNW2Vector("MRPGangColor", Vector(0.93, 0.42, 0.32))
end

function ENT:CanTool() return false end
function ENT:CanProperty() return false end

