-- oink.industries
-- lua source: addons/mrp_incendie/lua/weapons/fire_hose.lua
AddCSLuaFile()











SWEP.PrintName = "Lance à incendie"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : arroser. Il faut une borne ou un engin du R.F.D. à portée de tuyau."
SWEP.Category = "ModernlyRP - Incendie"
SWEP.Slot = 2
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModelFOV = 80
SWEP.UseHands = true
SWEP.ViewModel = "models/craphead_scripts/ocrp2/props_meow/weapons/c_firehose.mdl"
SWEP.WorldModel = "models/craphead_scripts/ocrp2/props_meow/weapons/w_firehose.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

SWEP.MRPWaterTool = "hose"

 
SWEP.MRPHints = { { bind = "+attack", text = "Arroser" } }

local DELAY = 0.15

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "Source")
end

function SWEP:Initialize()
	self:SetHoldType("shotgun")
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + DELAY)

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if SERVER then
		self:SetSource(MRP_Incendie.HoseSource(owner) or NULL)
	end

	local source = self:GetSource()

	if not IsValid(source) then
		if self.Spraying then
			self.Spraying = false
			MRP_Incendie.LoopStop(self, "hose_close")
		end
		if SERVER then MRP_Incendie.Hint(owner, "Pas d'eau : approchez-vous d'une borne ou d'un engin du R.F.D. qui en a encore.") end
		return
	end

	if not self.Spraying then
		self.Spraying = true
		self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	end
	MRP_Incendie.LoopStart(self, "hose_loop", "hose_open")

	MRP_Incendie.SprayEffect(owner, true)

	if SERVER then
		MRP_Incendie.DrawWater(source, DELAY)
		MRP_Incendie.Spray(owner, 400, 150, MRP_Incendie.Num("hose_power"), "hose")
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
		self:SendWeaponAnim(ACT_VM_IDLE)
		MRP_Incendie.LoopStop(self, "hose_close")
	end

	 
	if SERVER and (self.NextLook or 0) < CurTime() then
		self.NextLook = CurTime() + 0.5
		if IsValid(owner) then self:SetSource(MRP_Incendie.HoseSource(owner) or NULL) end
	end
end

