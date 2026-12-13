-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_four/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Fonderie"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.AutomaticFrameAdvance = true
ENT.MRPMinerKind = "smelter"

 
function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Ore")
	self:NetworkVar("Int", 2, "Queue")
	self:NetworkVar("Float", 0, "ProcStart")
	self:NetworkVar("Float", 1, "ProcEnd")

	for i = 1, MRP_Miner.ORES do
		self:NetworkVar("Int", 2 + i, "Count" .. i)
	end
end

function ENT:GetHopper(i)
	local f = self["GetCount" .. i]
	return f and f(self) or 0
end

function ENT:SetHopper(i, n)
	local f = self["SetCount" .. i]
	if f then f(self, math.max(0, math.floor(n))) end
end

