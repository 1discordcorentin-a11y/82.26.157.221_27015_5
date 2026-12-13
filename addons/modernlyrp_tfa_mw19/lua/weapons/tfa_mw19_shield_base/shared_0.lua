-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_shield_base/shared.lua
 
 
 
 
 
 
 
AddCSLuaFile()
AddCSLuaFile("cl_shield.lua")

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

if not MW2TFA.Shield then
	include("autorun/mw2tfa_shield.lua")
end

SWEP.Base = "tfa_mw19_base"
DEFINE_BASECLASS(SWEP.Base)

local S = MW2TFA.Shield
local CV = S.CV

SWEP.IsMW2TFAShield = true
SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.PrintName = "MW2019 TFA Shield Base"
SWEP.DrawCrosshair = false  

 
 
 
 
SWEP.Shield_HoldTypes = {idle = "normal", aim = "revolver", down = "normal", crouch = "knife", reload = "normal"}

 
SWEP.Shield_FireAimDelta = 0.65

if CLIENT then
	include("cl_shield.lua")
end

 
 
 

function SWEP:GetShieldBash()
	local t = self:GetNW2Float("MW2TFA_ShieldBash", 0)
	if CLIENT and self.Shield_BashLocal and self.Shield_BashLocal > t then return self.Shield_BashLocal end
	return t
end

function SWEP:SetShieldBash(t)
	self:SetNW2Float("MW2TFA_ShieldBash", t)
end

function SWEP:GetShieldStagger()
	return self:GetNW2Float("MW2TFA_ShieldStagger", 0)
end

function SWEP:SetShieldStagger(t)
	self:SetNW2Float("MW2TFA_ShieldStagger", t)
end

function SWEP:Shield_IsStaggered()
	return S.Pulse(self:GetShieldStagger(), S.StaggerTime) > 0.35
end

 
function SWEP:Shield_GunUp()
	return self:GetIronSights() and self:GetMWAimDelta() >= self.Shield_FireAimDelta and not self:Shield_IsStaggered()
end

 
 
 

function SWEP:MW_ApplyToTFA()
	BaseClass.MW_ApplyToTFA(self)

	local ht = self.Shield_HoldTypes
	self.HoldType = ht.idle
	self.DefaultHoldType = ht.idle
	self.IronSightHoldTypeOverride = ht.aim
	self.SprintHoldTypeOverride = ht.down
	self.CrouchHoldTypeOverride = ht.crouch
	self.ReloadHoldTypeOverride = ht.reload
	self.ReloadHoldType = nil  

	 
	self.IronSightsReloadEnabled = false

	 
	 
	local mult = CV.ReloadTime:GetFloat()
	local rates = self.SequenceRateOverride

	if istable(rates) and mult > 1 and self.MW then
		for key, anim in pairs(self.MW.Animations or {}) do
			if istable(anim) and istable(anim.Sequences) and string.sub(string.lower(key), 1, 6) == "reload" then
				for _, seq in ipairs(anim.Sequences) do
					if rates[seq] then rates[seq] = rates[seq] / mult end
				end
			end
		end
	end

	 
	if self.Secondary_TFA then
		self.Secondary_TFA.CanBash = false
	end

	self:ClearStatCache()
end

function SWEP:ProcessHoldType()
	local ht = self.Shield_HoldTypes
	self.CrouchHoldType = self:GetIronSights() and ht.aim or ht.crouch
	return BaseClass.ProcessHoldType(self)
end

function SWEP:PrimaryAttack()
	if not self:Shield_GunUp() then
		local owner = self:GetOwner()

		 
		if IsValid(owner) and owner:IsPlayer() and owner:KeyPressed(IN_ATTACK) and not self:GetIronSights() and not owner:KeyDown(IN_ATTACK2) then
			self:Shield_Bash()
		end

		return
	end

	return BaseClass.PrimaryAttack(self)
end

 
function SWEP:AltAttack()
	self:Shield_Bash()
end

 
function SWEP:MW_TriggerLogic()
	if not self:Shield_GunUp() then
		if self:GetMWTriggerDown() then self:SetMWTriggerDown(false) end
		 
		if self.GetMWClickTime and self:GetMWClickTime() > 0 then self:SetMWClickTime(0) end
		return
	end

	return BaseClass.MW_TriggerLogic(self)
end

function SWEP:Deploy()
	local ret = BaseClass.Deploy(self)

	self.Shield_Holstering = nil
	self:EmitSoundNet(S.Sounds.Draw)

	if CLIENT then
		self.Shield_DeployFrac = 0
	end

	return ret
end

 
function SWEP:Holster(target)
	if not self.Shield_Holstering then
		self.Shield_Holstering = true
		self:EmitSoundNet(S.Sounds.Holster)
	end

	return BaseClass.Holster(self, target)
end

function SWEP:Think2(is_working_out_prediction_errors)
	BaseClass.Think2(self, is_working_out_prediction_errors)

	 
	local aiming = self:GetIronSights()

	if self.Shield_WasAiming ~= nil and aiming ~= self.Shield_WasAiming and IsFirstTimePredicted() then
		self:EmitSoundNet(aiming and S.Sounds.AimIn or S.Sounds.AimOut)
	end

	self.Shield_WasAiming = aiming
end

 
 
 

function SWEP:Shield_Bash()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

	local now = CurTime()
	if now < self:GetNextPrimaryFire() or now < self:GetNextSecondaryFire() then return end
	if not TFA.Enum.ReadyStatus[self:GetStatus()] or self:GetSprinting() or self:Shield_IsStaggered() then return end

	local cooldown = CV.BashCooldown:GetFloat()
	self:SetNextPrimaryFire(now + cooldown)
	self:SetNextSecondaryFire(now + cooldown)

	if IsFirstTimePredicted() then
		owner:ViewPunch(Angle(-2.5, 1.2, 0.5))
		if CLIENT then self.Shield_BashLocal = now end
	end

	if CLIENT then return end

	 
	 
	self:SetShieldBash(now)

	local start = owner:GetShootPos()
	local dir = owner:GetAimVector()

	owner:LagCompensation(true)
	local tr = util.TraceHull({
		start = start,
		endpos = start + dir * 56,
		mins = Vector(-10, -10, -12),
		maxs = Vector(10, 10, 12),
		filter = owner,
		mask = MASK_SHOT_HULL
	})
	owner:LagCompensation(false)

	if not tr.Hit then
		owner:EmitSound(S.Sounds.BashMiss)
		return
	end

	sound.Play("modernlyrp/shields/coup_impact.ogg", tr.HitPos, 75, math.random(95, 105), 1)

	local ent = tr.Entity
	if not IsValid(ent) then return end

	local push = CV.BashPush:GetFloat()
	local flat = Vector(dir.x, dir.y, 0):GetNormalized()

	local dmg = DamageInfo()
	dmg:SetDamage(CV.BashDamage:GetFloat())
	dmg:SetDamageType(DMG_CLUB)
	dmg:SetAttacker(owner)
	dmg:SetInflictor(self)
	dmg:SetDamagePosition(tr.HitPos)
	dmg:SetDamageForce(dir * push * 40)
	ent:TakeDamageInfo(dmg)
	if S.Bashed then S.Bashed(ent) end

	if ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() then
		ent:SetVelocity(flat * push + Vector(0, 0, 90))
	else
		local phys = ent:GetPhysicsObject()
		if IsValid(phys) then phys:ApplyForceOffset(dir * push * math.min(phys:GetMass(), 150), tr.HitPos) end
		self:HandleDoor(tr)
	end
end

 

function SWEP:OnRemove()
	if CLIENT then self:Shield_RemoveModels() end
	return BaseClass.OnRemove(self)
end

TFA.FillMissingMetaValues(SWEP)

