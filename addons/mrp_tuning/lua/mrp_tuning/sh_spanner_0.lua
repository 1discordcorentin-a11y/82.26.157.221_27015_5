-- oink.industries
-- lua source: addons/mrp_tuning/lua/mrp_tuning/sh_spanner.lua































MRP_Tuning = MRP_Tuning or {}

local T = MRP_Tuning

T.SpannerViewModel = "models/weapons/tfa_nmrih/v_me_wrench.mdl"
T.SpannerModel = "models/weapons/tfa_nmrih/w_me_wrench.mdl"

if SERVER then util.PrecacheModel(T.SpannerModel) end

 
T.SpannerStep = 1.07
T.SpannerCooldown = 0.6
 
T.SpannerAnimRate = 1.29 / T.SpannerCooldown
 
T.SpannerHitAt = 0.4

 
local IDLE_AFTER = 0.7

local SWEP = { Primary = {}, Secondary = {} }

SWEP.Base = T.WrenchClass
SWEP.PrintName = "Clé anglaise"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Visez un point de réparation d'une voiture au devis accepté et maintenez le clic gauche : la clé frappe coup par coup."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.ViewModel = T.SpannerViewModel
SWEP.WorldModel = T.SpannerModel
SWEP.ViewModelFOV = 50
SWEP.UseHands = true
SWEP.HoldType = "knife"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.ToolKind = "spanner"
SWEP.StrokeFX = T.FX_HIT
SWEP.DrawFX = T.FX_DRAW2

 
 
SWEP.ToolModel = T.SpannerModel

local function play(self, name, rate)
	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()
	if not IsValid(vm) then return 0 end
	local seq = vm:LookupSequence(name)
	if not seq or seq < 0 then return 0 end
	vm:SendViewModelMatchingSequence(seq)
	vm:SetPlaybackRate(rate or 1)
	return vm:SequenceDuration(seq) / (rate or 1)
end

function SWEP:Deploy()
	local base = weapons.GetStored(T.WrenchClass)
	if base and base.Deploy then base.Deploy(self) end
	local t = play(self, "Draw", 1.2)
	self:SetNextPrimaryFire(CurTime() + math.min(t, 0.5))
	self.mrpIdleAt = CurTime() + t
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + T.SpannerCooldown)

	 
	 
	local ply = self:GetOwner()
	if IsValid(ply) then ply:SetAnimation(PLAYER_ATTACK1) end

	 
	local t = play(self, "Attack_Quick", T.SpannerAnimRate)
	self.mrpIdleAt = CurTime() + t

	if SERVER then
		self.mrpLastStrike = CurTime()
		self.mrpStrikeAt = CurTime() + T.SpannerCooldown * T.SpannerHitAt
	end
end

 
 
function SWEP:Think()
	 
	if self.mrpIdleAt and CurTime() >= self.mrpIdleAt then
		self.mrpIdleAt = nil
		play(self, "Idle", 1)
	end

	if CLIENT then return end

	 
	if self.mrpStrikeAt and CurTime() >= self.mrpStrikeAt then
		self.mrpStrikeAt = nil
		self:Strike(T.SpannerStep)
	end

	if not (self:GetTask() ~= "" or self:GetWorking()) then return end

	local ply = self:GetOwner()
	local held = IsValid(ply) and ply:KeyDown(IN_ATTACK)

	if not held or CurTime() - (self.mrpLastStrike or 0) > IDLE_AFTER then
		self:SetTask("")
		self:SetWorking(false)
	end
end

if CLIENT then
	 
	 
	function SWEP:PreDrawViewModel() end

	function SWEP:GetViewModelPosition(pos, ang)
		return pos, ang
	end

	 
	 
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
		pos = pos + ang:Forward() * 0 + ang:Right() * 2 + ang:Up() * 2
		ang:RotateAroundAxis(ang:Up(), -1)
		ang:RotateAroundAxis(ang:Right(), 5)
		ang:RotateAroundAxis(ang:Forward(), 178)

		self:SetRenderOrigin(pos)
		self:SetRenderAngles(ang)
		self:SetupBones()
		self:DrawModel()
	end
end

weapons.Register(SWEP, T.SpannerClass)

