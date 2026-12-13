-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_power.lua





















local M = MRP_Miner

 
M.PowerKinds = { crusher = true, smelter = true, press = true, hub = true, splitter = true, packer = true }

function M.PowerUse(kind)
	return M.PowerKinds[kind] and M.Num("power_use_" .. kind) or 0
end

 
 
 
function M.PowerOf(ent)
	if not M.Bool("power", true) then return 1 end
	if not IsValid(ent) then return 1 end
	return ent:GetNW2Float("mrpPower", 1)
end

 
function M.Unpowered(ent)
	return M.PowerOf(ent) <= 0
end

 

local PLANT = {
	Type = "anim", Base = "base_anim",
	PrintName = "Centrale à charbon", Author = "ModernlyRP", Category = "ModernlyRP",
	Spawnable = false, AdminOnly = true,
	MRPMinerKind = "plant",
}

function PLANT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")        
	self:NetworkVar("Int", 1, "Fuel")         
	self:NetworkVar("Int", 2, "Machines")     
	self:NetworkVar("Bool", 0, "On")          
	self:NetworkVar("Float", 0, "Load")       
	self:NetworkVar("Float", 1, "Output")     
	self:NetworkVar("Float", 2, "Demand")     
	self:NetworkVar("Float", 3, "Burn")       
end

 
function PLANT:Running()
	return self:GetOn() and self:GetFuel() > 0
end

if CLIENT then
	function PLANT:Draw()
		self:DrawModel()
		if M.FXDraw then M.FXDraw(self, "plant") end
	end
	function PLANT:Think()
		if M.FXThink then M.FXThink(self, "plant") end
	end
	function PLANT:OnRemove()
		if M.FXRemove then M.FXRemove(self) end
	end
end

scripted_ents.Register(PLANT, M.Classes.plant)

 
 
 
M.PLANT_TIERS = 3

function M.PlantTier(ent)
	return IsValid(ent) and math.Clamp(ent:GetNW2Int("mrpTier", 1), 1, M.PLANT_TIERS) or 1
end

 
function M.TierOutput(tier)
	return M.Num(tier <= 1 and "power_output" or ("power_output" .. math.min(tier, M.PLANT_TIERS)))
end

 
function M.TierPrice(tier)
	return M.Int("power_upgrade" .. tier)
end

 

local POLE = {
	Type = "anim", Base = "base_anim",
	PrintName = "Poteau électrique", Author = "ModernlyRP", Category = "ModernlyRP",
	Spawnable = false, AdminOnly = true,
	MRPMinerKind = "pole",
}

function POLE:SetupDataTables()
	self:NetworkVar("Bool", 0, "Live")        
end

if CLIENT then
	function POLE:Draw() self:DrawModel() end
end

scripted_ents.Register(POLE, M.Classes.pole)

