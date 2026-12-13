-- oink.industries
-- lua source: addons/mrp_miner/lua/mrp_miner/sh_pickaxe.lua















local M = MRP_Miner

M.PioCheClass = "mrp_miner_pioche"

local RAISE_RATE, CHOP_RATE = 2.6, 2.1       
local CHOP_HIT = 0.24                         
local REST = 0.12                             

local SWEP = {}

SWEP.Base = "weapon_base"
SWEP.PrintName = "Pioche"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic : frapper (par-dessus la tête). Clic droit : le sac."
 
 
SWEP.MRPHints = {
	{ bind = "+attack", text = "Frapper la roche" },
	{ bind = "+attack2", text = "Ouvrir le sac" },
}
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.UseHands = true                          
SWEP.ViewModel = "models/weapons/tfa_nmrih/v_me_pickaxe.mdl"
SWEP.WorldModel = "models/weapons/tfa_nmrih/w_me_pickaxe.mdl"
SWEP.ViewModelFOV = 54
SWEP.Slot = 0
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false                    
SWEP.HoldType = "melee2"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "ChopAt")     
	self:NetworkVar("Float", 1, "HitAt")      
	self:NetworkVar("Float", 2, "IdleAt")
end

if CLIENT then
	 
	 
	 
	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()
		local bone = IsValid(owner) and owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and owner:GetBoneMatrix(bone)
		if not m then
			self:SetRenderOrigin(nil)
			self:SetRenderAngles(nil)
			return self:DrawModel()
		end
		local pos, ang = m:GetTranslation(), m:GetAngles()
		pos = pos + ang:Forward() * 0.5 + ang:Right() * 1 + ang:Up() * -4.7
		ang:RotateAroundAxis(ang:Up(), -1)
		ang:RotateAroundAxis(ang:Right(), 5)
		ang:RotateAroundAxis(ang:Forward(), 178)
		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
		self:SetupBones()
		self:DrawModel()
	end
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

local function play(self, name, rate)
	local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
	if not IsValid(vm) then return 0 end
	local seq = vm:LookupSequence(name)
	if not seq or seq < 0 then return 0 end
	vm:SendViewModelMatchingSequence(seq)
	vm:SetPlaybackRate(rate)
	return vm:SequenceDuration(seq) / rate
end

function SWEP:Deploy()
	self:SetChopAt(0)
	self:SetHitAt(0)
	local t = play(self, "Draw", 1.2)
	self:SetNextPrimaryFire(CurTime() + math.min(t, 0.6))
	self:SetIdleAt(CurTime() + t)
	return true
end

function SWEP:Holster()
	self:SetChopAt(0)
	self:SetHitAt(0)
	return true
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	 
	 
	local mul = M.SwingMul(owner)
	local raise = play(self, "Attack_Charge_Begin", RAISE_RATE / mul)
	local vm = owner:GetViewModel()
	local chopSeq = IsValid(vm) and vm:LookupSequence("Attack_Charge_End") or -1
	local chop = (IsValid(vm) and chopSeq >= 0) and vm:SequenceDuration(chopSeq) / (CHOP_RATE / mul) or 0.9 * mul

	self:SetChopAt(CurTime() + raise)
	self:SetHitAt(CurTime() + raise + chop * CHOP_HIT)
	self:SetIdleAt(CurTime() + raise + chop)
	self:SetNextPrimaryFire(CurTime() + raise + chop * 0.62 + REST * mul)

	owner:SetAnimation(PLAYER_ATTACK1)
	self:EmitSound("weapons/iceaxe/iceaxe_swing1.wav", 60, math.random(85, 100))
end

function SWEP:SecondaryAttack() end    
function SWEP:Reload() end

function SWEP:Think()
	local now = CurTime()

	local chopAt = self:GetChopAt()
	if chopAt > 0 and now >= chopAt then
		self:SetChopAt(0)
		play(self, "Attack_Charge_End", CHOP_RATE / M.SwingMul(self:GetOwner()))
	end

	local hitAt = self:GetHitAt()
	if hitAt > 0 and now >= hitAt then
		self:SetHitAt(0)
		local owner = self:GetOwner()
		if IsValid(owner) then
			owner:ViewPunch(Angle(2.5, math.Rand(-0.6, 0.6), 0))
			if SERVER and M.PickSwing then M.PickSwing(owner, self) end
		end
	end

	local idleAt = self:GetIdleAt()
	if idleAt > 0 and now >= idleAt and self:GetChopAt() == 0 and self:GetHitAt() == 0 then
		self:SetIdleAt(0)
		play(self, "Idle", 1)
	end
end

weapons.Register(SWEP, M.PioCheClass)

 
 
if DarkRP and DarkRP.getJobByCommand then
	local job = DarkRP.getJobByCommand(M.JobCommand)
	if job then
		job.weapons = job.weapons or {}
		table.RemoveByValue(job.weapons, "tfa_nmrih_pickaxe")
		if not table.HasValue(job.weapons, M.PioCheClass) then table.insert(job.weapons, M.PioCheClass) end
	end
end

