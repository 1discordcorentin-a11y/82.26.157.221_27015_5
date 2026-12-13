-- oink.industries
-- lua source: addons/mrp_heist/lua/weapons/mrp_heist_guide.lua








AddCSLuaFile()

SWEP.PrintName = "Carnet du braqueur"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : ouvrir le carnet."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 7
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_lab/binderblue.mdl"
SWEP.UseHands = false
SWEP.HoldType = "slam"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)

	if CLIENT and IsFirstTimePredicted() and MRP_Heist and MRP_Heist.OpenGuide then
		MRP_Heist.OpenGuide()
	end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

 
function SWEP:PreDrawViewModel() return true end

