-- oink.industries
-- lua source: addons/mrp_bank/lua/entities/mrp_bank_terminal/shared.lua








ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Terminal de paiement"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
 
 
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")    
	self:NetworkVar("Int", 0, "Price")
	self:NetworkVar("Int", 1, "Version")          
	self:NetworkVar("String", 0, "Label")
	self:NetworkVar("Float", 0, "PaidAt")         
end

