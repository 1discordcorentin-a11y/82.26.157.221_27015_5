-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_repartiteur/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Répartiteur"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "splitter"

 
function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Pulse")    

	for i = 1, MRP_Miner.ORES do
		self:NetworkVar("Int", i - 1, "Out" .. i)
	end
	self:NetworkVar("Int", MRP_Miner.ORES, "Out" .. MRP_Miner.COAL_SLOT)    
end

function ENT:GetRoute(i)
	local f = self["GetOut" .. i]
	return f and f(self) or 2
end

function ENT:SetRoute(i, out)
	local f = self["SetOut" .. i]
	if f then f(self, out) end
end

