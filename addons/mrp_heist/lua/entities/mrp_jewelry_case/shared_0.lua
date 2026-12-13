-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_jewelry_case/shared.lua















ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bijouterie : vitrine"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Kind")
	self:NetworkVar("String", 1, "Pieces")
	self:NetworkVar("Int", 0, "Glass")
	self:NetworkVar("Int", 1, "Stock")
	self:NetworkVar("Int", 2, "GlassHP")
	self:NetworkVar("Bool", 0, "Locked")
	self:NetworkVar("Bool", 1, "Lasers")
	self:NetworkVar("Float", 0, "LockedAt")
end

