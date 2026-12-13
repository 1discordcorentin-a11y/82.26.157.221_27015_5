-- oink.industries
-- lua source: addons/modernlyrp_tfa_mw19/lua/weapons/tfa_mw19_launcher_base/shared.lua
 
 
 
 
 
 
 
AddCSLuaFile()

if not MW2TFA or not MW2TFA.Loaded then
	include("autorun/mw2tfa_init.lua")
end

SWEP.Base = "tfa_mw19_base"
DEFINE_BASECLASS(SWEP.Base)

SWEP.IsMW2TFALauncher = true
SWEP.Spawnable = false
SWEP.AdminSpawnable = false
SWEP.PrintName = "MW TFA Launcher Base"

 
SWEP.Launcher_FireAimDelta = 0.95

local U = MW2TFA.Utils
local IronStatus = TFA.Enum.IronStatus
local ReloadStatus = TFA.Enum.ReloadStatus

local function usesLauncherLogic(self)
	if not self.MW or not self.MW.UseLauncherLogic then return false end
	local owner = self:GetOwner()
	return IsValid(owner) and owner:IsPlayer()
end

 
 
 

 
 
 
function SWEP:MW_LauncherAimThink()
	if not usesLauncherLogic(self) then return end

	local owner = self:GetOwner()
	local attack = owner:KeyDown(IN_ATTACK)
	local raw = self:GetIronSightsRaw()

	if attack then
		if not raw and self:Clip1() > 0 and IronStatus[self:GetStatus()] and not self:GetSprinting()
			and not self:IsSafety() and self.MW_CanAim ~= false then
			self:SetIronSightsRaw(true)
		end
	elseif raw and not owner:KeyDown(IN_ATTACK2) then
		self:SetIronSightsRaw(false)
	end
end

function SWEP:Think2(is_working_out_prediction_errors)
	self:MW_LauncherAimThink()

	BaseClass.Think2(self, is_working_out_prediction_errors)

	 
	if SERVER then
		local loaded = self:Clip1() > 0
		if self:GetNW2Bool("MW2TFA_RocketLoaded", true) ~= loaded then
			self:SetNW2Bool("MW2TFA_RocketLoaded", loaded)
		end
	end
end

 
function SWEP:CanPrimaryAttack()
	if usesLauncherLogic(self) and self:GetMWAimDelta() < self.Launcher_FireAimDelta then
		return false
	end

	return BaseClass.CanPrimaryAttack(self)
end

 
function SWEP:MW_UsesSimpleTrigger()
	if usesLauncherLogic(self) then return false end

	return BaseClass.MW_UsesSimpleTrigger(self)
end

 
 
function SWEP:MW_TriggerDelayThink()
	if usesLauncherLogic(self) and self:GetMWAimDelta() < self.Launcher_FireAimDelta then return end

	return BaseClass.MW_TriggerDelayThink(self)
end

 
 
 

if CLIENT then
	local hidden = Vector(0, 0, 0)
	local shown = Vector(1, 1, 1)

	function SWEP:MW_LauncherRocketShown(firstPerson)
		if firstPerson then
			return self:Clip1() > 0 or ReloadStatus[self:GetStatus()] == true
		end

		return self:GetNW2Bool("MW2TFA_RocketLoaded", true)
	end

	function SWEP:PreDrawViewModel(vm, wep, ply, flags)
		local ret = BaseClass.PreDrawViewModel(self, vm, wep, ply, flags)

		local bone = self.MW and self.MW.LauncherRocketBone and IsValid(vm) and U.LookupBoneCached(vm, self.MW.LauncherRocketBone)

		if bone and bone >= 0 then
			 
			vm:ManipulateBoneScale(bone, self:MW_LauncherRocketShown(true) and shown or hidden)
			self.MW_LauncherVMBone = bone
		end

		return ret
	end

	function SWEP:ViewModelDrawn(vm, flags)
		local ret = BaseClass.ViewModelDrawn(self, vm, flags)

		if self.MW_LauncherVMBone and IsValid(vm) then
			vm:ManipulateBoneScale(self.MW_LauncherVMBone, shown)
			self.MW_LauncherVMBone = nil
		end

		return ret
	end

	function SWEP:DrawWorldModel(flags)
		local bone = self.MW and self.MW.LauncherRocketBone and U.LookupBoneCached(self, self.MW.LauncherRocketBone)

		if bone and bone >= 0 then
			local scale = self:MW_LauncherRocketShown(false) and shown or hidden
			if self:GetManipulateBoneScale(bone) ~= scale then
				self:ManipulateBoneScale(bone, scale)
			end
		end

		return BaseClass.DrawWorldModel(self, flags)
	end
end

TFA.FillMissingMetaValues(SWEP)

