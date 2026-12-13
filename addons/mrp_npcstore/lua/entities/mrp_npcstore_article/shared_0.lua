-- oink.industries
-- lua source: addons/mrp_npcstore/lua/entities/mrp_npcstore_article/shared.lua








ENT.Type = "anim"
ENT.Base = "base_anim"

ENT.PrintName = "Article"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

 
ENT.MaxSize = 14

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "ArticleName")
	self:NetworkVar("Bool", 0, "Damaged")
end

