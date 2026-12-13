-- oink.industries
-- lua source: addons/mrp_phone/lua/weapons/mrp_phone.lua
AddCSLuaFile()
DEFINE_BASECLASS("weapon_base")




















SWEP.PrintName = "Téléphone"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Purpose = "Tout gérer à distance."
SWEP.Instructions = "Clic gauche : prendre en main. Clic droit ou clic dans le vide : reposer."

SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/iphone17pro/iphone17pro.mdl"
SWEP.UseHands = false
SWEP.HoldType = "slam"

SWEP.Slot = 1
SWEP.SlotPos = 0
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.SelfieHoldType = "pistol"

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Selfie")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

 
 
 
function SWEP:TranslateActivity(act)
	local want = self:GetSelfie() and self.SelfieHoldType or self.HoldType
	if self.MRPHold ~= want then
		self.MRPHold = want
		self:SetHoldType(want)
	end
	return BaseClass.TranslateActivity(self, act)
end

function SWEP:Deploy()
	return true
end

function SWEP:Holster()
	if SERVER then self:SetSelfie(false) end
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.3)

	if CLIENT and IsFirstTimePredicted() and MRP_Phone.OS then
		 
		if MRP_Phone.OS.Primary and MRP_Phone.OS.Primary() then return end
		MRP_Phone.OS.Focus()
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)

	 
	if CLIENT and IsFirstTimePredicted() and MRP_Phone.OS and MRP_Phone.OS.KeepAwake and MRP_Phone.OS.KeepAwake()
		and MRP_Phone.OS.state == "peek" then
		MRP_Phone.OS.Focus()
	end
end

function SWEP:Reload() end

 
 
function SWEP:PreDrawViewModel() return true end

 
 
function SWEP:DrawWorldModel()
	if MRP_Phone.DrawWorldPhone then MRP_Phone.DrawWorldPhone(self) end
end

function SWEP:DrawWorldModelTranslucent() end
function SWEP:ShouldDropOnDie() return false end

