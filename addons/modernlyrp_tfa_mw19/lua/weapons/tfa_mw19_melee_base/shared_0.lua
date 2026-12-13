-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_melee_base/shared.lua
 
 
 
 
 
 
 
 
AddCSLuaFile()

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

SWEP.Base = "tfa_mw19_base"
DEFINE_BASECLASS(SWEP.Base)

SWEP.IsMW2TFAMelee = true
SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.PrintName = "MW TFA Melee Base"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Ammo = "none"
SWEP.Primary.Automatic = true

SWEP.Secondary.CanBash = true
SWEP.Secondary.BashSound = ""  
SWEP.Secondary.BashInterrupt = false
SWEP.Secondary.IronSightsEnabled = false
SWEP.Secondary.BashDamageType = DMG_SLASH

 

local function meleeData(self)
	local A = self.MW and self.MW.Animations
	return A and A.Melee, A and A.Melee_Hit
end

 
function SWEP:MW_ApplyToTFA()
	BaseClass.MW_ApplyToTFA(self)

	local S, T = self.Secondary, self.Secondary_TFA
	T.CanBash = true
	T.BashDelay = S.BashDelay
	T.BashEnd = S.BashEnd
	T.BashDamageType = S.BashDamageType
	T.BashSound = S.BashSound
	T.BashInterrupt = false
	self:ClearStatCache()
end

function SWEP:PrimaryAttack()
	self:AltAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
end

function SWEP:CanPrimaryAttack()
	return false
end

 
function SWEP:MW_UsesSimpleTrigger()
	return false
end

 
function SWEP:BashAnim()
	if not IsFirstTimePredicted() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner.AnimRestartGesture then return end

	owner:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_KNIFE, true)
end

local surfaceSound = {
	[MAT_FLESH] = "Flesh", [MAT_ALIENFLESH] = "Flesh", [MAT_BLOODYFLESH] = "Flesh", [MAT_ANTLION] = "Flesh",
	[MAT_CONCRETE] = "Cement", [MAT_TILE] = "Cement", [MAT_DIRT] = "Soft", [MAT_SAND] = "Soft", [MAT_GRASS] = "Soft",
	[MAT_SNOW] = "Soft", [MAT_FOLIAGE] = "Soft", [MAT_SLOSH] = "Soft", [MAT_PLASTIC] = "Soft",
	[MAT_METAL] = "Metal", [MAT_GRATE] = "Metal", [MAT_VENT] = "Metal", [MAT_COMPUTER] = "Metal",
	[MAT_WOOD] = "Wood"
}

 
function SWEP:HandleBashAttack()
	local owner = self:GetOwner()
	local melee, meleeHit = meleeData(self)
	if not IsValid(owner) or not melee or not meleeHit then return end

	owner:LagCompensation(true)
	local tr = self:MW_MeleeTrace()
	owner:LagCompensation(false)

	if not tr or not tr.Hit then return end

	 

	local sounds = self.MW.MeleeSounds
	if sounds and not (game.SinglePlayer() and CLIENT) then
		local snd = sounds[surfaceSound[tr.MatType] or "Cement"] or sounds.Cement
		if snd and IsFirstTimePredicted() then
			self:EmitSound(snd)
		end
	end

	if CLIENT then return end

	local hit = tr.Entity
	if not IsValid(hit) and not tr.HitWorld then return end

	local damage = (meleeHit.Damage or 50) * (self.ConDamageMultiplier or 1)
	local dir = owner:EyeAngles():Forward()

	local dmg = DamageInfo()
	dmg:SetAttacker(owner)
	dmg:SetInflictor(self)
	dmg:SetDamage(damage)
	dmg:SetDamageType(meleeHit.DamageType or DMG_SLASH)
	dmg:SetDamagePosition(tr.HitPos)
	dmg:SetDamageForce(dir * damage * 50)

	if IsValid(hit) then
		hit:DispatchTraceAttack(dmg, tr, dir)
	end
end

