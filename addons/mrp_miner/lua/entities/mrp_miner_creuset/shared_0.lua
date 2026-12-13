-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_creuset/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Creuset"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "crucible"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Ore")
	self:NetworkVar("Float", 0, "CoolEnd")
end

