-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/entities/mrp_fentanyl_item/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Objet de laboratoire"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

ENT.MRPFentanylItem = true







function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Units")
	self:NetworkVar("Int", 1, "Dose")
	self:NetworkVar("Float", 0, "Quality")
	self:NetworkVar("Entity", 0, "Dock")    
	self:NetworkVar("Bool", 0, "Shaken")     
	self:NetworkVar("Float", 1, "ShakeEnd")  
	self:NetworkVar("Float", 2, "ShakeProgress")  
end

