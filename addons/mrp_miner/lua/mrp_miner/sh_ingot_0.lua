-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_ingot.lua













local M = MRP_Miner

local ENT = {}

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Lingot"
ENT.Author = "ModernlyRP"
ENT.Category = "ModernlyRP"
ENT.Spawnable = false
ENT.AdminOnly = true
ENT.MRPMinerKind = "ingot"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Ore")
end

 
 
local function oreOfModel(model)
	local id = string.match(string.lower(model or ""), "ingot_([a-z]+)_b%.mdl$") or string.match(string.lower(model or ""), "ingot_([a-z]+)%.mdl$")
	return id and M.OreById[id] and M.OreById[id].index or nil
end
M.IngotOreOfModel = oreOfModel

if SERVER then
	function ENT:Initialize()
		local index = self.mrpOre or oreOfModel(self:GetModel()) or 1
		index = math.Clamp(index, 1, M.ORES)

		self:SetModel(M.IngotModel(index))
		self:SetOre(index)
		 
		self.PrintName = "Lingot de " .. string.lower(M.Ores[index].name)
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetUseType(SIMPLE_USE)
		self:SetModelScale(M.IngotScale, 0)
		self:Activate()

		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:SetMass(12)       
			phys:Wake()
		end

		self.mrpDie = CurTime() + (M.Num and M.Num("ingot_life") or 900)
	end

	function ENT:Use(ply)
		if not IsValid(ply) or not ply:IsPlayer() or self.mrpUsed or self:IsPlayerHolding() then return end
		ply:PickupObject(self)
	end

	 
	function ENT:Think()
		if self:IsPlayerHolding() then
			self.mrpDie = CurTime() + (M.Num and M.Num("ingot_life") or 900)
		elseif CurTime() >= (self.mrpDie or 0) then
			self:Remove()
			return
		end

		self:NextThink(CurTime() + 5)
		return true
	end
else
	function ENT:Initialize()
		if M.AttachPlate then M.AttachPlate(self, "ingot") end
	end

	function ENT:Draw()
		self:DrawModel()
	end

	function ENT:OnRemove()
		if MRP and MRP.World then MRP.World.Detach(self) end
	end
end

scripted_ents.Register(ENT, M.Classes.ingot)

 
hook.Add("MRP.Inventory.StackMax", "MRP_Miner.Ingot", function(class)
	if class == M.Classes.ingot then return 20 end
end)

 
hook.Add("MRP.Inventory.AllowClass", "MRP_Miner.Ingot", function(kind, class)
	if kind == "entity" and class == M.Classes.ingot then return true end
end)

