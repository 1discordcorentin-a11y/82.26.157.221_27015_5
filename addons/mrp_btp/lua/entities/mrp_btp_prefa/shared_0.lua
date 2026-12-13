-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_prefa/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Atelier de préfabrication"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE
ENT.MRPBTPKind = "prefa"

 
ENT.BoxMins = Vector(-26, -78, 0)
ENT.BoxMaxs = Vector(26, 85, 64)

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Prime")
	self:NetworkVar("Int", 2, "Phase")       
	self:NetworkVar("Int", 3, "Recipe")      
	self:NetworkVar("Int", 4, "Step")        
	self:NetworkVar("Int", 5, "Made")        
	self:NetworkVar("Float", 0, "StateEnd")
	self:NetworkVar("Float", 1, "Progress")
	self:NetworkVar("Float", 2, "MixStart")
	self:NetworkVar("Float", 3, "SetEnd")    
	self:NetworkVar("String", 0, "Letter")
end

