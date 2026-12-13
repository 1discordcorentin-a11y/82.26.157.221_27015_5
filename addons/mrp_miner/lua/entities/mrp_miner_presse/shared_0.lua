-- oink.industries
-- lua source: addons/mrp_miner/lua/entities/mrp_miner_presse/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Presse à lingots"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "press"

 
 
 
function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "State")

	for i = 1, MRP_Miner.MOULDS do
		self:NetworkVar("Int", i, "Mould" .. i)
		self:NetworkVar("Float", i - 1, "At" .. i)
		 
		 
		self:NetworkVar("Float", MRP_Miner.MOULDS + i - 1, "PressMul" .. i)
		self:NetworkVar("Float", 2 * MRP_Miner.MOULDS + i - 1, "CoolMul" .. i)
	end
end

 
function ENT:MouldTimes(i)
	local M = MRP_Miner
	local pm = self["GetPressMul" .. i] and self["GetPressMul" .. i](self) or 0
	local cm = self["GetCoolMul" .. i] and self["GetCoolMul" .. i](self) or 0
	return M.Num("press_time") * (pm > 0 and pm or 1), M.Num("ingot_cool") * (cm > 0 and cm or 1)
end

function ENT:GetMould(i)
	local f = self["GetMould" .. i]
	return f and f(self) or 0
end

function ENT:GetPoured(i)
	local f = self["GetAt" .. i]
	return f and f(self) or 0
end

 
 
 
 
 
 
function ENT:MouldPhase(i)
	if self:GetMould(i) <= 0 then return "empty", 0, 0 end

	local M = MRP_Miner
	local t = CurTime() - self:GetPoured(i)
	local stamp, cool = self:MouldTimes(i)
	local pour = M.PourTime or 2.5

	if t < pour then return "pour", 1, t / pour end
	t = t - pour
	if t < cool then return "cool", 1 - t / cool, t / cool end
	t = t - cool
	if t < stamp then return "press", 0, t / stamp end
	return "done", 0, 1
end

