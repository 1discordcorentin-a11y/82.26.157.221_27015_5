-- oink.industries
-- lua source: addons/mrp_heist/lua/entities/mrp_jewelry_point/shared.lua











ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Bijouterie : point"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "Kind")
	self:NetworkVar("Float", 0, "Progress")
	self:NetworkVar("Bool", 0, "Armed")
	self:NetworkVar("Bool", 1, "Broken")
	self:NetworkVar("Bool", 2, "Jammed")
end

