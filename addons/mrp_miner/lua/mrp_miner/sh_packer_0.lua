-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_packer.lua















local M = MRP_Miner

 

local PACKER = {
	Type = "anim", Base = "base_anim",
	PrintName = "Emballeur", Author = "ModernlyRP", Category = "ModernlyRP",
	Spawnable = false, AdminOnly = true,
	MRPMinerKind = "packer",
}

function PACKER:SetupDataTables()
	self:NetworkVar("Int", 0, "State")
	for i = 1, M.ORES do self:NetworkVar("Int", i, "Count" .. i) end
	 
	 
	self:NetworkVar("Int", M.ORES + 1, "Cap")
	self:NetworkVar("Float", 0, "PackCycle")      
end

 
function PACKER:CrateCap()
	local f = self.GetCap
	local c = f and f(self) or 0
	return c > 0 and c or M.Int("crate_size")
end

function PACKER:GetCount(i)
	local f = self["GetCount" .. i]
	return f and f(self) or 0
end

function PACKER:Total()
	local n = 0
	for i = 1, M.ORES do n = n + self:GetCount(i) end
	return n
end

if CLIENT then
	 
	function PACKER:Draw()
		self:DrawModel()
		if M.FXDraw then M.FXDraw(self, "packer") end
	end
	function PACKER:OnRemove()
		if M.FXRemove then M.FXRemove(self) end
	end
end

scripted_ents.Register(PACKER, M.Classes.packer)

 

local CRATE = {
	Type = "anim", Base = "base_anim",
	PrintName = "Caisse de lingots", Author = "ModernlyRP", Category = "ModernlyRP",
	Spawnable = false, AdminOnly = true,
	MRPMinerKind = "crate",
}

function CRATE:SetupDataTables()
	for i = 1, M.ORES do self:NetworkVar("Int", i - 1, "Count" .. i) end
	self:NetworkVar("Int", M.ORES, "Cap")
end

CRATE.GetCount = PACKER.GetCount
CRATE.Total = PACKER.Total
CRATE.CrateCap = PACKER.CrateCap

if CLIENT then
	function CRATE:Initialize()
		if M.AttachPlate then M.AttachPlate(self, "crate") end
	end
	function CRATE:Draw() self:DrawModel() end
	function CRATE:OnRemove()
		if MRP and MRP.World then MRP.World.Detach(self) end
	end
end

scripted_ents.Register(CRATE, M.Classes.crate)

 
hook.Add("MRP.Inventory.AllowClass", "MRP_Miner.Crate", function(kind, class)
	if class == M.Classes.crate then return true end
end)

