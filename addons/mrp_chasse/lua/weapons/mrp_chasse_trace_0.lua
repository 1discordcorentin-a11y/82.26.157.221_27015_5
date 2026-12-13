-- oink.industries
-- lua source: addons/mrp_chasse/lua/weapons/mrp_chasse_trace.lua


















AddCSLuaFile()

SWEP.PrintName = "Outil de tracé (chasse)"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche : point. Clic droit : retirer. Rechargement : enregistrer et régler."
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 5
SWEP.SlotPos = 10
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

local function editeur() return MRP_Chasse and MRP_Chasse.Trace end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.15)
	local Ed = CLIENT and IsFirstTimePredicted() and editeur()
	if Ed then Ed.Primary() end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.15)
	local Ed = CLIENT and IsFirstTimePredicted() and editeur()
	if Ed then Ed.Secondary() end
end

 
 
function SWEP:Reload() end

