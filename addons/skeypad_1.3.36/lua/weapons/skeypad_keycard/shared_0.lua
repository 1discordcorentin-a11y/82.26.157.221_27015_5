-- oink.industries
-- lua source: addons/skeypad_1.3.36/lua/weapons/skeypad_keycard/shared.lua
SWEP.Category = "sKeypad"
SWEP.Author = "Stromic"
SWEP.PrintName = "Keycard"
SWEP.Slot = 4
SWEP.SlotPos = 24
SWEP.DrawAmmo = false

SWEP.DrawCrosshair = false
SWEP.Weight = 2
SWEP.AutoSwitchTo = true
SWEP.UseHands = true
SWEP.AutoSwitchFrom = true
SWEP.HoldType = "none"
SWEP.ShowWorldModel = false
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.ViewModel = ""
SWEP.WorldModel = ""

SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.Ammo ="none"


function SWEP:PrimaryAttack()
	if CLIENT then return true end
	local owner = self:GetOwner()
	local ent = owner:GetEyeTrace().Entity
	if !IsValid(ent) or ent:GetClass() ~= "s_keypad" or ent:GetBodygroup(2) ~= 2 or ent:GetSkin() ~= 0 or ent.broken or ent.alarm then return end
	if !ent:VerifyKeycard(owner) then return end
	self:Remove()
end

function SWEP:SecondaryAttack()
end
