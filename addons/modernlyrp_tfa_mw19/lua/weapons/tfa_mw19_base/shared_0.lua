-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_base/shared.lua
 
 
 
 
AddCSLuaFile()

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

SWEP.Base = "tfa_bash_base"
DEFINE_BASECLASS(SWEP.Base)

SWEP.IsMW2TFAWeapon = true
SWEP.TFADataVersion = 1
SWEP.Category = "ModernlyRP | TFA MW"
SWEP.Author = "Infinity Ward / Modern Wokefare team - TFA bridge"
SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.PrintName = "MW2019 TFA Base"

SWEP.UseHands = true
SWEP.ViewModelFOV = 64
SWEP.ViewModelFlip = false
SWEP.DrawCrosshair = true
SWEP.DrawCrosshairIronSights = false

 
SWEP.CanJam = false
SWEP.FireSoundAffectedByClipSize = false
SWEP.LuaShellEject = false
SWEP.ShellEffectOverride = ""
SWEP.LuaShellEffect = ""
SWEP.MuzzleFlashEnabled = true
SWEP.CustomMuzzleFlash = true
SWEP.SmokeParticle = ""
SWEP.EjectionSmokeEnabled = false
SWEP.TracerCount = 0
SWEP.TracerName = ""
SWEP.ProceduralHolsterEnabled = false
SWEP.BlowbackEnabled = false
SWEP.IronSightsReloadEnabled = true
SWEP.IronSightsReloadLock = false
SWEP.AllowSprintAttack = false
SWEP.Idle_Mode = TFA.Enum.IDLE_ANI
SWEP.Idle_Blend = 0
SWEP.Idle_Smooth = 0
SWEP.Sights_Mode = TFA.Enum.LOCOMOTION_ANI
SWEP.Sprint_Mode = TFA.Enum.LOCOMOTION_ANI
SWEP.Walk_Mode = TFA.Enum.LOCOMOTION_LUA
SWEP.Customize_Mode = TFA.Enum.LOCOMOTION_LUA
SWEP.CameraAttachments = {}
SWEP.CameraAttachment = -1
SWEP.ViewBob_Draw = false
SWEP.ViewBob_Holster = false
SWEP.ViewBob_Reload = false
SWEP.ViewBob_Pump = false
SWEP.ViewBob_Bash = false
SWEP.ViewBob_Inspect = false

SWEP.IronSightsPosition = Vector(0, 0, 0)
SWEP.IronSightsAngle = Vector(0, 0, 0)
SWEP.SprintViewModelPosition = Vector(0, 0, 0)
SWEP.SprintViewModelAngle = Vector(0, 0, 0)
SWEP.InspectPos = Vector(0, 0, 0)
SWEP.InspectAng = Vector(0, 0, 0)
SWEP.CrouchViewModelPosition = Vector(0, 0, 0)
SWEP.CrouchViewModelAngle = Vector(0, 0, 0)

SWEP.Primary.Damage = 30
SWEP.Primary.NumShots = 1
SWEP.Primary.ClipSize = 30
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Ammo = "ar2"
SWEP.Primary.Automatic = true
SWEP.Primary.RPM = 600
SWEP.Primary.Spread = 0.01
 
SWEP.Primary.FiresUnderwater = false
SWEP.Primary.IronAccuracy = 0
SWEP.Primary.KickUp = 0.3
SWEP.Primary.KickDown = 0.3
SWEP.Primary.KickHorizontal = 0.2
SWEP.Primary.StaticRecoilFactor = 0
SWEP.Primary.Sound = "Weapon_AR2.Single"
SWEP.Primary.DisplayFalloff = true
SWEP.Primary.SpreadMultiplierMax = 1
SWEP.Primary.SpreadIncrement = 0
SWEP.Primary.SpreadRecovery = 1

SWEP.Secondary.CanBash = false  
SWEP.Secondary.BashDamage = 50
SWEP.Secondary.BashLength = 50
SWEP.Secondary.BashDelay = 0.1
SWEP.Secondary.BashDamageType = DMG_CLUB
SWEP.Secondary.BashInterrupt = false

SWEP.MWClass = nil  
SWEP.MW = nil  

local function shared(path)
	AddCSLuaFile(path)
	include(path)
end

local function client(path)
	AddCSLuaFile(path)
	if CLIENT then include(path) end
end

shared("sh_customization.lua")
shared("sh_anims.lua")
shared("sh_attack.lua")
shared("sh_behaviour.lua")
shared("sh_mechanics.lua")
client("cl_viewmodel.lua")
client("cl_render.lua")
client("cl_worldmodel.lua")

 
 
 

function SWEP:SetupDataTables()
	BaseClass.SetupDataTables(self)

	self:NetworkVarTFA("Float", "MWAimDelta")
	self:NetworkVarTFA("Float", "MWCone")
	self:NetworkVarTFA("Int", "MWSprayRounds")
	self:NetworkVarTFA("Int", "MWPenetrationCount")
	self:NetworkVarTFA("Float", "MWBreathingDelta")
	self:NetworkVarTFA("Bool", "MWOutOfBreath")
	self:NetworkVarTFA("Angle", "MWBreathingAngle")
	self:NetworkVarTFA("Float", "MWTacStanceDelta")
	self:NetworkVarTFA("Bool", "MWTacStance")
	self:NetworkVarTFA("Int", "MWAimMode")
	self:NetworkVarTFA("Float", "MWAimModeDelta")
	self:NetworkVarTFA("Bool", "MWBipodDeployed")
	self:NetworkVarTFA("Bool", "MWTriggerDown")
	self:NetworkVarTFA("Float", "MWReloadSoundsStart")
	self:NetworkVarTFA("Int", "MWReloadSoundsSeq")

	 
	self:NetworkVarTFA("Bool", "MWRechambered")
	self:NetworkVarTFA("Int", "MWRoundsUntilRechamber")
	self:NetworkVarTFA("Float", "MWRechamberHalf")
	self:NetworkVarTFA("Int", "MWReloadPhase")
	self:NetworkVarTFA("String", "MWReloadSeq")
	self:NetworkVarTFA("Float", "MWReloadNextInsert")
	self:NetworkVarTFA("Float", "MWReloadCycleEnd")
	self:NetworkVarTFA("Int", "MWReloadIndex")
	self:NetworkVarTFA("Bool", "MWMagInserted")
	self:NetworkVarTFA("Bool", "MWReloadEmptyVariant")
	self:NetworkVarTFA("Float", "MWTriggerStart")
	self:NetworkVarTFA("Bool", "MWTriggerFired")
	 
	self:NetworkVarTFA("Float", "MWClickTime")
end

 
 
 

function SWEP:Initialize()
	self.m_CustomizationInUse = {}
	self.MW = nil

	if CLIENT then
		self.Camera = {
			Shake = 0,
			Fov = 0,
			AimDelta = 0,
			AimModeDelta = 0,
			FovAdditive = 0,
			LerpCustomization = 0,
			LerpBreathing = Angle(0, 0, 0),
			SprayEffect = 0
		}
	end

	 
	self:SetMWRechambered(true)

	BaseClass.Initialize(self)

	 
	if not self.MW then
		self:MW_BuildCustomizedGun()
	end

	if self:GetMWBreathingDelta() == 0 then
		self:SetMWBreathingDelta(1)
	end
end

function SWEP:Deploy()
	if not self.MW then
		self:MW_BuildCustomizedGun()
	end

	self:SetMWAimDelta(0)
	self:SetMWSprayRounds(0)
	self:SetMWTacStance(false)
	self:SetMWTacStanceDelta(0)
	self:SetMWAimMode(0)
	self:SetMWAimModeDelta(0)
	self:SetMWBipodDeployed(false)
	self:SetMWTriggerDown(false)
	self:MW_ResetMechanics()

	 
	 
	if SERVER and not self.MW_FirstDrawDone then
		self.MW_FirstDrawDone = true

		if self:Clip1() == self.MW_StaticDefaultClip then
			self:SetClip1(self:MW_GetMaxClipWithChamber())
		end
	end

	return BaseClass.Deploy(self)
end

function SWEP:Holster(target)
	local ret = BaseClass.Holster(self, target)

	if ret and CLIENT then
		self:MW_StopViewModelEffects()
	end

	return ret
end

function SWEP:OnRemove()
	self:MW_RemoveAllAttachments()

	if CLIENT then
		self:MW_StopViewModelEffects()
		self:MW_RemoveAimRig()
	end

	return BaseClass.OnRemove(self)
end

function SWEP:OnReloaded()
	if BaseClass.OnReloaded then
		BaseClass.OnReloaded(self)
	end

	self:MW_BuildCustomizedGun()
end

function SWEP:Think2(is_working_out_prediction_errors)
	BaseClass.Think2(self, is_working_out_prediction_errors)

	if not self.MW then return end

	self:MW_Think(is_working_out_prediction_errors)
end

TFA.FillMissingMetaValues(SWEP)

