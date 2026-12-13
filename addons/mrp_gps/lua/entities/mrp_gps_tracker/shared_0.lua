-- oink.industries
-- lua source: addons/mrp_gps/lua/entities/mrp_gps_tracker/shared.lua














ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Traceur GPS"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

ENT.ModelCivil = "models/modernlyrp/gps/tracker.mdl"
ENT.ModelPolice = "models/modernlyrp/gps/dart.mdl"

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Police")      
	self:NetworkVar("Bool", 1, "Revealed")    
	self:NetworkVar("Bool", 2, "Flat")        
	self:NetworkVar("Float", 0, "Born")       
	self:NetworkVar("Float", 1, "Dies")       
end

