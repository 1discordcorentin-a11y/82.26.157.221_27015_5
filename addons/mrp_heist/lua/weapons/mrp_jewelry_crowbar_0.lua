-- oink.industries
-- lua source: addons/mrp_heist/lua/weapons/mrp_jewelry_crowbar.lua












AddCSLuaFile()

SWEP.PrintName = "Marteau brise-vitre"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : frapper. Trois coups brisent une vitrine."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 0
SWEP.SlotPos = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

 
 
SWEP.ViewModel = "models/weapons/c_crowbar.mdl"
SWEP.WorldModel = "models/safety_hammer/safety_hammer.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = true
SWEP.HoldType = "melee"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local RANGE = 72
local DAMAGE = 12
local DELAY = 0.6

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	self:SetNextPrimaryFire(CurTime() + DELAY)

	owner:SetAnimation(PLAYER_ATTACK1)
	owner:LagCompensation(true)

	local start = owner:GetShootPos()
	local tr = util.TraceHull({
		start = start,
		endpos = start + owner:GetAimVector() * RANGE,
		filter = owner,
		mins = Vector(-6, -6, -6),
		maxs = Vector(6, 6, 6),
		mask = MASK_SHOT_HULL,
	})

	owner:LagCompensation(false)

	if tr.Hit then
		self:SendWeaponAnim(ACT_VM_HITCENTER)
		self:EmitSound("Weapon_Crowbar.Melee_Hit")
	else
		self:SendWeaponAnim(ACT_VM_MISSCENTER)
		self:EmitSound("Weapon_Crowbar.Single")
	end

	if SERVER and IsValid(tr.Entity) then
		local dmg = DamageInfo()
		dmg:SetDamage(DAMAGE)
		dmg:SetDamageType(DMG_CLUB)
		dmg:SetAttacker(owner)
		dmg:SetInflictor(self)
		dmg:SetDamagePosition(tr.HitPos)
		dmg:SetDamageForce(owner:GetAimVector() * 1500)

		tr.Entity:TakeDamageInfo(dmg)
	end
end

function SWEP:SecondaryAttack() end

if SERVER then return end









local OFFSET_POS = Vector(2.5, -1.43, 2.47)
local OFFSET_ANG = Angle(1, 90, 167.8)

 
SWEP.MRPViewOffset = Vector(-14, 3, 12)

local function J() return MRP_Jewelry end

function SWEP:GetViewModelPosition(pos, ang)
	if J() and J().ToolViewPosition then return J().ToolViewPosition(self, pos, ang) end
	return pos, ang
end

 
 
function SWEP:PreDrawViewModel(vm)
	if J() and J().DrawToolView then J().DrawToolView(self, vm, OFFSET_POS, OFFSET_ANG) end
	return true
end

function SWEP:DrawWorldModel()
	local owner = self:GetOwner()

	if IsValid(owner) and J() and J().DrawToolInHand and J().DrawToolInHand(self, owner, OFFSET_POS, OFFSET_ANG) then
		return
	end

	self:DrawModel()
end

function SWEP:OnRemove()
	if IsValid(self.mrpToolModel) then self.mrpToolModel:Remove() end
end

