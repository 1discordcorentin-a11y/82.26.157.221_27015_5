-- oink.industries
-- lua source: addons/mrp_incendie/lua/weapons/fire_molotov.lua
AddCSLuaFile()









SWEP.PrintName = "Cocktail Molotov"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : lancer."
SWEP.Category = "ModernlyRP - Incendie"
SWEP.Slot = 4
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModelFOV = 75
SWEP.UseHands = true
SWEP.ViewModel = "models/craphead_scripts/ocrp2/props_meow/weapons/c_molotov.mdl"
SWEP.WorldModel = "models/craphead_scripts/ocrp2/props_meow/weapons/w_molotov.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
	self:SetHoldType("grenade")
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	 
	MRP_Incendie.ToolSound(self, "molo_light", 65)
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) or self.Thrown then return end

	self:SetNextPrimaryFire(CurTime() + 2)
	owner:SetAnimation(PLAYER_ATTACK1)
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	MRP_Incendie.ToolSound(self, "molo_throw", 70)

	if CLIENT then return end

	self.Thrown = true

	local bottle = ents.Create("fire_molotov_object")
	if not IsValid(bottle) then return end

	bottle:SetPos(owner:GetShootPos() + owner:GetAimVector() * 20)
	bottle:SetOwner(owner)
	bottle.mrpThrower = owner
	bottle:Spawn()

	local phys = bottle:GetPhysicsObject()
	if IsValid(phys) then phys:ApplyForceCenter(owner:GetAimVector() * 1400) end

	timer.Simple(0.6, function()
		if IsValid(self) and IsValid(owner) then owner:StripWeapon(self:GetClass()) end
	end)
end

function SWEP:SecondaryAttack() end

