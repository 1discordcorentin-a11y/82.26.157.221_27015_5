-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_mur/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Mur de chantier"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.MRPBTPKind = "mur"

 
 
ENT.BoxMins = Vector(-10, -78, 0)
ENT.BoxMaxs = Vector(10, 78, 70)

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Prime")
	self:NetworkVar("Int", 2, "Slots")       
	self:NetworkVar("Float", 0, "StateEnd")
	self:NetworkVar("Float", 1, "Progress")
	self:NetworkVar("Float", 2, "BuiltAt")   
	self:NetworkVar("String", 0, "Letter")
end

