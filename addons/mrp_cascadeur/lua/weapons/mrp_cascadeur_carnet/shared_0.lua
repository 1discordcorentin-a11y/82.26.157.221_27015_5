-- oink.industries
-- lua source: addons/mrp_cascadeur/lua/weapons/mrp_cascadeur_carnet/shared.lua










SWEP.Base         = "weapon_base"
SWEP.PrintName    = "Carnet de constats"
SWEP.Author       = "ModernlyRP"
SWEP.Purpose      = "En main, vous êtes assuré."
SWEP.Instructions = "Clic gauche : se jeter. Clic droit : vos sinistres."
SWEP.Category     = "ModernlyRP"

SWEP.Spawnable     = false
SWEP.AdminOnly     = false
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false
SWEP.Slot          = 1
SWEP.SlotPos       = 9
SWEP.HoldType      = "slam"

SWEP.ViewModel  = ""
SWEP.WorldModel = "models/props_lab/clipboard.mdl"
SWEP.UseHands   = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Reload() end

