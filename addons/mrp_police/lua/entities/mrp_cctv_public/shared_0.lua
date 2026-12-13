-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_cctv_public/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Caméra de bâtiment"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH






function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Jammed")       
	self:NetworkVar("Bool", 1, "Broken")       

	self:NetworkVar("String", 0, "Label")      
	self:NetworkVar("String", 1, "Batiment")   

	self:NetworkVar("Int", 0, "HP")
	self:NetworkVar("Int", 1, "MaxHP")

	self:NetworkVar("Float", 0, "RepairAt")    
end

 
 
function ENT:GetMounted() return true end

 
 
function ENT:EntityDamage()
	return true
end

