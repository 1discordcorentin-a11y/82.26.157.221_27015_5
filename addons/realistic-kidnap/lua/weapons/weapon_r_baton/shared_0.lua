-- oink.industries
-- lua source: addons/realistic-kidnap/lua/weapons/weapon_r_baton/shared.lua
if SERVER then
	AddCSLuaFile("shared.lua")
end

if CLIENT then
	SWEP.PrintName = "Baton"
	SWEP.Slot = 2
	SWEP.SlotPos = 1
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

SWEP.Author = "ToBadForYou"
SWEP.Instructions = "Left Click: Knock someone out. (Only works if you are hitting from behind)"
SWEP.Contact = ""
SWEP.Purpose = ""

SWEP.HoldType = "melee2";
SWEP.ViewModel = "models/weapons/v_stunbaton.mdl"
SWEP.WorldModel = "models/weapons/w_stunbaton.mdl"
SWEP.UseHands = true

SWEP.ViewModelFOV = 62
SWEP.ViewModelFlip = false
SWEP.AnimPrefix	 = "melee2"
SWEP.Category = "ToBadForYou"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize() self:SetWeaponHoldType("melee2") end

function SWEP:HitFromBack(Player)
	local angle = self.Owner:GetAngles().y - Player:GetAngles().y
	if angle < -180 then angle = 360 + angle end
	if angle <= 100 and angle >= -100 then 
		return true 
	else	
		return false
	end
end

function SWEP:PrimaryAttack()	
	local Trace = self.Owner:GetEyeTrace()
	local TPlayer = Trace.Entity
	self.Weapon:SetNextPrimaryFire(CurTime() + 3)
	if !self.Owner:RKS_CanKO() then if SERVER then TBFY_Notify(self.Owner, 1, 4, "This job can't use this SWEP.") end return end
	
	local Distance = self.Owner:EyePos():Distance(TPlayer:GetPos());
	if Distance > 125 or !IsValid(TPlayer) or !TPlayer:IsPlayer() then return false; end		
	
	if self:HitFromBack(TPlayer) then
		if TPlayer:RKSImmune() then if SERVER then TBFY_Notify(self.Owner, 1, 4, "This job can't be knocked out.") end return end
		self.Weapon:EmitSound("npc/vort/claw_swing" .. math.random(1, 2) .. ".wav")
		self.Owner:SetAnimation(PLAYER_ATTACK1)
		self.Weapon:SendWeaponAnim(ACT_VM_HITCENTER)
		timer.Simple(.2, function()
			if IsValid(self.Weapon) then
				self.Weapon:EmitSound("physics/body/body_medium_impact_hard" .. math.random(1, 6) .. ".wav")
				if SERVER then
					TPlayer:RKSKnockout(self.Owner)
				end
			end
		end)
	end
end
