-- oink.industries
-- lua source: addons/mrp_btp/lua/entities/mrp_btp_palette/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Palette de parpaings"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Count")
end

