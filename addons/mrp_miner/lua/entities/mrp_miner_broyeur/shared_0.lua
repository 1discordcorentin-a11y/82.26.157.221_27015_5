-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_broyeur/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Concasseur"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "crusher"

 
function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	self:NetworkVar("Int", 1, "Ore")
	self:NetworkVar("Float", 0, "ProcStart")
	self:NetworkVar("Float", 1, "ProcEnd")

	for i = 1, MRP_Miner.ORES do
		self:NetworkVar("Int", 1 + i, "In" .. i)
		self:NetworkVar("Int", 1 + MRP_Miner.ORES + i, "Out" .. i)
	end
end

local function getter(prefix)
	return function(self, i)
		local f = self["Get" .. prefix .. i]
		return f and f(self) or 0
	end
end

local function setter(prefix)
	return function(self, i, n)
		local f = self["Set" .. prefix .. i]
		if f then f(self, math.max(0, math.floor(n))) end
	end
end

ENT.GetHopper, ENT.SetHopper = getter("In"), setter("In")
ENT.GetOutput, ENT.SetOutput = getter("Out"), setter("Out")

