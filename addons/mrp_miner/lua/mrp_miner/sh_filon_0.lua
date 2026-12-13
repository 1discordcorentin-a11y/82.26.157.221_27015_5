-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_filon.lua











local M = MRP_Miner

local ENT = {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Filon"
ENT.Author = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "filon"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Ore")
	self:NetworkVar("Int", 1, "Hits")
	self:NetworkVar("Int", 2, "HitsMax")
end

if SERVER then
	function ENT:Initialize()
		local ore = math.Clamp(self.mrpOre or 1, 1, M.ORES)

		self:SetModel(M.Model("rock", ore))
		self:SetModelScale(M.FilonScale, 0)
		self:SetOre(ore)

		local mn, mx = self:GetModelBounds()
		self:PhysicsInitBox(mn * M.FilonScale, mx * M.FilonScale)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_NONE)
		local phys = self:GetPhysicsObject()
		if IsValid(phys) then phys:EnableMotion(false) end

		 
		self:SetHitsMax(M.FilonHits(ore))
		self.mrpDie = CurTime() + M.Num("filon_life")
		self.DoNotDuplicate = true
	end

	function ENT:OnTakeDamage(dmg)
		if M.FilonDamaged then M.FilonDamaged(self, dmg) end
	end

	function ENT:Think()
		if CurTime() >= (self.mrpDie or 0) then
			self:Remove()
			return
		end
		self:NextThink(CurTime() + 5)
		return true
	end
else
	function ENT:Initialize()
		if M.AttachPlate then M.AttachPlate(self, "filon") end
	end

	function ENT:ImpactTrace() return true end

	 
	 
	 
	 
	function ENT:Draw()
		local ore = self:GetOre()
		if self.mrpLook ~= ore and M.FilonMaterial then
			self.mrpLook = ore
			self:SetMaterial(M.FilonMaterial(ore) or "")
		end
		self:DrawModel()
	end

	 
	 
	ENT.RenderGroup = RENDERGROUP_BOTH
	function ENT:DrawTranslucent()
		if M.FilonGlint then M.FilonGlint(self) end
	end

	function ENT:OnRemove()
		if MRP and MRP.World then MRP.World.Detach(self) end
	end
end

scripted_ents.Register(ENT, M.Classes.filon)

