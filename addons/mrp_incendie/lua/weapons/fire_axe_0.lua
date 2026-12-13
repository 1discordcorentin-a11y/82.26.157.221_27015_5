-- oink.industries
-- lua source: addons/mrp_incendie/lua/weapons/fire_axe.lua
AddCSLuaFile()









SWEP.PrintName = "Hache de pompier"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : frapper. Force les portes près d'un incendie."
SWEP.Category = "ModernlyRP - Incendie"
SWEP.Slot = 2
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModelFOV = 75
SWEP.UseHands = true
SWEP.ViewModel = "models/craphead_scripts/ocrp2/props_meow/weapons/c_axe.mdl"
SWEP.WorldModel = "models/craphead_scripts/ocrp2/props_meow/weapons/w_axe.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

 
SWEP.MRPHints = { { bind = "+attack", text = "Forcer la porte" } }

function SWEP:Initialize()
	self:SetHoldType("melee2")
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	self:SetNextPrimaryFire(CurTime() + 1)
	owner:SetAnimation(PLAYER_ATTACK1)
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	MRP_Incendie.ToolSound(self, "axe_swing", 70)

	if SERVER then MRP_Incendie.AxeHit(owner, self) end
end

function SWEP:SecondaryAttack() end

