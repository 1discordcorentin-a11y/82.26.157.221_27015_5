-- oink.industries
-- lua source: addons/mrp_gps/lua/weapons/mrp_gps_tool.lua















AddCSLuaFile()

SWEP.PrintName = "Outil de tracé (GPS)"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche : point. Clic droit : retirer. Rechargement : panneau."
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 5
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("pistol")
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.15)

	if CLIENT and IsFirstTimePredicted() and MRP_GPS and MRP_GPS.Editor then
		MRP_GPS.Editor.Primary()
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.15)

	if CLIENT and IsFirstTimePredicted() and MRP_GPS and MRP_GPS.Editor then
		MRP_GPS.Editor.Secondary()
	end
end

 
 
function SWEP:Reload() end

