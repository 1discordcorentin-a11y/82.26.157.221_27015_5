-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_cctv_camera/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Caméra de surveillance"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	 
	 
	self:NetworkVar("Entity", 0, "owning_ent")

	self:NetworkVar("Bool", 0, "Mounted")    
	self:NetworkVar("Bool", 1, "Jammed")     

	self:NetworkVar("String", 0, "Label")    

	self:NetworkVar("Int", 0, "HP")
	self:NetworkVar("Int", 1, "MaxHP")
end







function ENT:EntityDamage()
	return true
end

