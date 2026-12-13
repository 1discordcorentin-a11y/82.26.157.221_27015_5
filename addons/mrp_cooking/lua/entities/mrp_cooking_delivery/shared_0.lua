-- oink.industries
-- lua source: addons/mrp_cooking/lua/entities/mrp_cooking_delivery/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Carton de livraison"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true






function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "StoredIn")
	self:NetworkVar("Int", 0, "Units")
	self:NetworkVar("Float", 0, "StoredAt")
end

