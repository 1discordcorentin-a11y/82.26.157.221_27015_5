-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_tranchee/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Tranchée"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH
ENT.MRPBTPKind = "tranchee"

 
 
 
 
ENT.BoxMins = Vector(-20, -82, -2)
ENT.BoxMaxs = Vector(20, 82, 30)

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Prime")
	self:NetworkVar("Int", 2, "Lit")         
	self:NetworkVar("Float", 0, "StateEnd")
	self:NetworkVar("Float", 1, "Progress")
	self:NetworkVar("Float", 2, "D0")        
	self:NetworkVar("Float", 3, "D1")
	self:NetworkVar("Float", 4, "D2")
	self:NetworkVar("Float", 5, "D3")
	self:NetworkVar("Float", 6, "FilledAt")  
	self:NetworkVar("String", 0, "Letter")
end

