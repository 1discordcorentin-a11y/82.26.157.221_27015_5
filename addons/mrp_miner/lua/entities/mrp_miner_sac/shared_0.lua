-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_sac/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sac de minerai"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "sack"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Count")
	self:NetworkVar("String", 0, "OwnerName")
end

