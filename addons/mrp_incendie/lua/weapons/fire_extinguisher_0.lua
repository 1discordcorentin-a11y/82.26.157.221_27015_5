-- oink.industries
-- lua source: addons/mrp_incendie/lua/weapons/fire_extinguisher.lua
AddCSLuaFile()










SWEP.PrintName = "Extincteur"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : éteindre. Se recharge près d'un engin du R.F.D. ou d'une borne."
SWEP.Category = "ModernlyRP - Incendie"
SWEP.Slot = 2
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModelFOV = 75
SWEP.UseHands = true
SWEP.ViewModel = "models/craphead_scripts/ocrp2/props_meow/weapons/c_extinguisher.mdl"
SWEP.WorldModel = "models/craphead_scripts/ocrp2/props_meow/weapons/w_extinguisher.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

SWEP.MRPWaterTool = "extinguisher"

 
SWEP.MRPHints = { { bind = "+attack", text = "Éteindre" } }

local DELAY = 0.1

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Charge")
end

function SWEP:Initialize()
	self:SetHoldType("normal")
	if SERVER then self:SetCharge(1) end
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + DELAY)

	local owner = self:GetOwner()
	if not IsValid(owner) or owner:WaterLevel() >= 3 then return end

	if self:GetCharge() <= 0 then
		self.Spraying = false
		MRP_Incendie.LoopStop(self, "ext_stop")

		if SERVER and (self.NextEmpty or 0) < CurTime() then
			self.NextEmpty = CurTime() + 0.8
			MRP_Incendie.ToolSound(self, "ext_empty", 65)
			MRP_Incendie.Hint(owner, "Extincteur vide : rechargez-le près d'un engin du R.F.D. ou d'une borne.")
		end
		return
	end

	self.Spraying = true
	MRP_Incendie.LoopStart(self, "ext_loop")

	self:SendWeaponAnim(ACT_VM_RECOIL1)
	MRP_Incendie.SprayEffect(owner, false)

	if SERVER then
		self:SetCharge(math.max(0, self:GetCharge() - DELAY / MRP_Incendie.Num("ext_seconds")))
		MRP_Incendie.Spray(owner, 150, 50, MRP_Incendie.Num("ext_power"), "extinguisher")
	end
end

function SWEP:SecondaryAttack() end

function SWEP:Holster()
	self.Spraying = false
	MRP_Incendie.LoopStop(self)
	return true
end

function SWEP:OnRemove()
	MRP_Incendie.LoopStop(self)
end

function SWEP:Think()
	local owner = self:GetOwner()

	if self.Spraying and IsValid(owner) and not owner:KeyDown(IN_ATTACK) then
		self.Spraying = false
		self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
		MRP_Incendie.LoopStop(self, "ext_stop")
	end

	if SERVER and (self.NextRefill or 0) < CurTime() then
		self.NextRefill = CurTime() + 1
		if self:GetCharge() < 1 and IsValid(owner) and MRP_Incendie.RefillNear(owner:GetPos()) then
			self:SetCharge(math.min(1, self:GetCharge() + 0.2))
		end
	end
end

