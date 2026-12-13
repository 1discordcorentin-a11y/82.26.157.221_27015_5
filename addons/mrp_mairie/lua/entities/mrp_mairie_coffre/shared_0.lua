-- oink.industries
-- lua source: addons/mrp_mairie/lua/entities/mrp_mairie_coffre/shared.lua









ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Coffre de la ville"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Ouvert")
	self:NetworkVar("Int", 0, "Stock")       
	self:NetworkVar("Float", 0, "FermeA")    
	self:NetworkVar("Float", 1, "PretA")     
end

