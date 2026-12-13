-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_hub.lua












local M = MRP_Miner

local ENT = {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Centrale de tri"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "hub"

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "Pulse")
	for i = 1, M.ORES do
		self:NetworkVar("Int", i - 1, "Stock" .. i)
		self:NetworkVar("Int", M.ORES + i - 1, "Out" .. i)
	end
	 
	self:NetworkVar("Int", 2 * M.ORES, "Stock" .. M.COAL_SLOT)
	self:NetworkVar("Int", 2 * M.ORES + 1, "Out" .. M.COAL_SLOT)
end

function ENT:GetStock(i) local f = self["GetStock" .. i] return f and f(self) or 0 end
function ENT:SetStock(i, n) local f = self["SetStock" .. i] if f then f(self, math.max(0, math.floor(n))) end end
function ENT:GetRoute(i) local f = self["GetOut" .. i] return f and f(self) or 4 end
function ENT:SetRoute(i, out) local f = self["SetOut" .. i] if f then f(self, out) end end

if SERVER then
	function ENT:Initialize()
		self:SetModel(M.Models.hub)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_NONE)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end

		for i = 1, M.SLOTS do self:SetRoute(i, 4) end       

		self.DoNotDuplicate = true
		self.nodupe = true
		self.onlyremover = true
	end

	function ENT:Think()
		if M.HubThink then M.HubThink(self) end
		self:NextThink(CurTime() + 0.4)
		return true
	end

	function ENT:Use(ply)
		if IsValid(ply) and ply:IsPlayer() and M.Hint then
			M.Hint(ply, "hub", "Visez la centrale : « Vider mon minerai brut », puis « Tableau de tri ».", "info", 8)
		end
	end
else
	function ENT:Initialize()
		if M.AttachPlate then M.AttachPlate(self, "hub") end
	end

	function ENT:Draw() self:DrawModel() end

	function ENT:OnRemove()
		if MRP and MRP.World then MRP.World.Detach(self) end
	end
end

scripted_ents.Register(ENT, M.Classes.hub)

