-- oink.industries
-- lua source: addons/mrp_police/lua/entities/mrp_cctv_monitor/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Moniteur de surveillance"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.RenderGroup = RENDERGROUP_OPAQUE






function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("Entity", 1, "Camera")

	self:NetworkVar("Int", 0, "FeedState")    
	self:NetworkVar("Int", 1, "Index")        
	self:NetworkVar("Int", 2, "Count")

	self:NetworkVar("String", 0, "FeedLabel")
	self:NetworkVar("Vector", 0, "FeedPos")
	self:NetworkVar("Angle", 0, "FeedAng")
end

