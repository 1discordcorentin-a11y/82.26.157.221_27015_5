-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_gisement/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Gisement"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "rock"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Ore")
	self:NetworkVar("Int", 1, "State")
	self:NetworkVar("Int", 2, "Reserve")
	self:NetworkVar("Int", 3, "ReserveMax")    
	self:NetworkVar("Float", 0, "Progress")
	self:NetworkVar("Float", 1, "StateEnd")
	self:NetworkVar("Bool", 0, "Rich")
end

