-- oink.industries
-- lua source: addons/mrp_chasse/lua/weapons/mrp_chasse_couteau.lua


















AddCSLuaFile()

local C = MRP_Chasse
local PACK = "tfa_mw19_tac_knife"

SWEP.Base = PACK
DEFINE_BASECLASS(PACK)

SWEP.PrintName = "Couteau de chasse"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.SubCategory = nil
SWEP.Instructions = "Clic sur une bête abattue : la saigner. Puis clic tenu et va-et-vient à la souris pour la peau. Gros gibier : un dernier coup pour la tête."
SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 5
SWEP.Reach = 95

 
function SWEP:CarcasseVisee()
	local owner = self:GetOwner()
	if not (IsValid(owner) and C and C.Classes) then return nil end
	local start = owner:GetShootPos()
	local tr = util.TraceHull({
		start = start, endpos = start + owner:GetAimVector() * self.Reach,
		filter = owner, mins = Vector(-3, -3, -3), maxs = Vector(3, 3, 3), mask = MASK_SHOT_HULL,
	})
	return C.CarcasseDe(tr.Entity), tr.HitPos
end

 
local function geste(self, nom, rate)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()
	if not IsValid(vm) then return 0 end
	local seq = vm:LookupSequence(nom)
	if not seq or seq < 0 then return 0 end
	if self.SendViewModelSeq then self:SendViewModelSeq(seq) else vm:SendViewModelMatchingSequence(seq) end
	vm:SetPlaybackRate(rate or 1)
	local d = vm:SequenceDuration(seq) / (rate or 1)
	self.mrpRepos = CurTime() + d
	owner:SetAnimation(PLAYER_ATTACK1)
	return d
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	 
	if C and C.Depece and C.Depece(owner) then
		self:SetNextPrimaryFire(CurTime() + 0.1)
		return
	end
	 
	 
	local carc, pos = self:CarcasseVisee()
	if not carc then
		self:SetNextPrimaryFire(CurTime() + 0.15)
		return
	end
	self:SetNextPrimaryFire(CurTime() + 0.6)
	geste(self, "melee_hit_0" .. math.random(1, 3), 1.25)
	if SERVER and C.Depecer then C.Depecer(owner, carc, pos) end
end

 
function SWEP:SecondaryAttack() end
function SWEP:AltAttack() end
function SWEP:HandleBashAttack() end
function SWEP:Reload() end







local GESTE = { [1] = "melee_hit_01", [-1] = "melee_hit_02" }
local GESTE_PART = 0.45  

function SWEP:GestePassage(dir, intervalle)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()
	if not IsValid(vm) then return end
	local nom = GESTE[dir] or GESTE[1]
	local seq = vm:LookupSequence(nom)
	if not seq or seq < 0 then return end
	local voulu = math.Clamp((intervalle or 0.4) * 0.9, 0.12, 0.5)
	local rate = math.Clamp(vm:SequenceDuration(seq) * GESTE_PART / voulu, 1, 8)
	geste(self, nom, rate)
end

 
function SWEP:Think(...)
	if self.mrpRepos and CurTime() > self.mrpRepos then
		self.mrpRepos = nil
		if self.MW_PlayAnim then self:MW_PlayAnim("Idle") end
	end
	return BaseClass.Think(self, ...)
end

if SERVER then
	function SWEP:ShouldDropOnDie() return false end
end

