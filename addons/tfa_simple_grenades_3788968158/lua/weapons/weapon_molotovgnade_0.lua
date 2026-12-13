-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/weapons/weapon_molotovgnade.lua
DEFINE_BASECLASS("weapon_bgrenade_base")

SWEP.Base = "weapon_bgrenade_base"

SWEP.PrintName = "Cocktail Molotov"
SWEP.Author = "Hozuk | Light"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.Category = "ModernlyRP | TFA MW"
SWEP.SubCategory = "Grenades"
SWEP.Slot = 4

SWEP.ViewModel = "models/simpnades/v_molotov.mdl"
SWEP.WorldModel = "models/simpnades/w_molotov.mdl"
SWEP.ViewModelFOV = 80

SWEP.Primary.Ammo = "ammo_molotov"

SWEP.GrenadeEntity = "ent_molotovnade"
SWEP.SpoonModel = nil

SWEP.AnimSequences = {
	pullpin_high = "pullback_high",
	pullpin_low  = "pullback_low",
	throw        = "throw",
	throw_low    = "lowthrow",
	draw         = "base_draw",
	idle         = "base_idle"
}

 
 
local LIT = { [TFA.Enum.STATUS_GRENADE_PULL] = true, [TFA.Enum.STATUS_GRENADE_READY] = true }

function SWEP:Think2(...)
	BaseClass.Think2(self, ...)
	if CLIENT then return end

	if LIT[self:GetStatus()] then
		if not self.BurnLoop then
			self.BurnLoop = CreateSound(self:GetOwner(), "nades/molotov/molotov_idle_burn_loop.wav")
			self.BurnLoop:SetSoundLevel(65)
			self.BurnLoop:Play()
		end
	else
		self:StopBurnLoop()
	end
end

function SWEP:StopBurnLoop()
	if self.BurnLoop then
		self.BurnLoop:Stop()
		self.BurnLoop = nil
	end
end

function SWEP:CreateGrenade()
	local grenade = BaseClass.CreateGrenade(self)
	self:StopBurnLoop()

	local ply = self:GetOwner()
	timer.Simple(0, function()
		if not IsValid(ply) then return end
		local vm = ply:GetViewModel()
		if IsValid(vm) then vm:StopParticles() end
	end)

	return grenade
end

function SWEP:Holster(...)
	self:StopBurnLoop()
	if BaseClass.Holster then return BaseClass.Holster(self, ...) end
	return true
end

function SWEP:OnRemove(...)
	self:StopBurnLoop()
	if BaseClass.OnRemove then return BaseClass.OnRemove(self, ...) end
end

