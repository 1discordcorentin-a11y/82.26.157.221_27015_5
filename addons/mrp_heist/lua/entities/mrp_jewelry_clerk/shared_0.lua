-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_jewelry_clerk/shared.lua











ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bijouterie : vendeur"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Kind")
	self:NetworkVar("Int", 0, "Mood")
end

