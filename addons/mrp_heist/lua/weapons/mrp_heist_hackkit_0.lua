-- oink.industries
-- lua source: addons/mrp_heist/lua/weapons/mrp_heist_hackkit.lua












AddCSLuaFile()

SWEP.PrintName = "Boîtier de piratage"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = ""
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/modernlyrp/piratage/boitier.mdl"
SWEP.UseHands = true
SWEP.HoldType = "slam"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary = SWEP.Primary

local NEW = "mrp_bank_hacktool"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

 
function SWEP:Equip(owner)
	if not SERVER or not IsValid(owner) then return end

	timer.Simple(0, function()
		if not IsValid(owner) or not owner:HasWeapon("mrp_heist_hackkit") then return end

		owner:StripWeapon("mrp_heist_hackkit")

		if weapons.GetStored(NEW) and not owner:HasWeapon(NEW) then owner:Give(NEW) end
	end)
end

function SWEP:ShouldDrawViewModel() return false end
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end

