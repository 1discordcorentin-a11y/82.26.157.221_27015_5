-- oink.industries
-- lua source: addons/mrp_hangar/lua/entities/mrp_hangar_tabac/shared.lua








ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Culture de tabac"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.PhysgunDisabled = true
ENT.m_tblToolsAllowed = {}

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Kind")
	self:NetworkVar("String", 1, "Lots")     
	self:NetworkVar("String", 2, "Path")     
	self:NetworkVar("String", 3, "Action")   
	self:NetworkVar("Int", 0, "Slot")
	self:NetworkVar("Int", 1, "Fresh")       
	self:NetworkVar("Int", 2, "Hopper")      
	self:NetworkVar("Int", 3, "Cap")         
	self:NetworkVar("Int", 4, "Level")       
	self:NetworkVar("Int", 5, "Leaves")      
	self:NetworkVar("Int", 6, "Yield")       
	self:NetworkVar("Int", 7, "Seeds")       
	self:NetworkVar("Int", 8, "Packs")       
	self:NetworkVar("Int", 9, "CartonCap")   
	self:NetworkVar("Int", 10, "Cartons")    
	self:NetworkVar("Int", 11, "PaletteCap")
	self:NetworkVar("Int", 12, "State")      
	self:NetworkVar("Int", 13, "Pots")       
	self:NetworkVar("Int", 14, "Shipped")    
	self:NetworkVar("Int", 15, "Etendoir")   
	self:NetworkVar("Bool", 0, "Planted")
	self:NetworkVar("Bool", 1, "Topped")
	self:NetworkVar("Float", 0, "ReadyAt")   
	self:NetworkVar("Float", 1, "GrowDur")   
	self:NetworkVar("Float", 2, "NextDry")   
	self:NetworkVar("Float", 3, "Period")    
	self:NetworkVar("Float", 4, "NextPack")  
	self:NetworkVar("Float", 5, "Grown")     
	self:NetworkVar("Float", 6, "GrownAt")
	self:NetworkVar("Float", 7, "WetUntil")  
	self:NetworkVar("Float", 8, "ShipAt")    
	self:NetworkVar("Float", 9, "T0")        
	self:NetworkVar("Float", 10, "T1")       
	self:NetworkVar("Float", 11, "Yaw")      
	self:NetworkVar("Int", 16, "Carry")      
end

 
function ENT:GetPlayerColor()
	return self:GetNW2Vector("MRPGangColor", Vector(0.93, 0.42, 0.32))
end

function ENT:CanTool() return false end
function ENT:CanProperty() return false end

