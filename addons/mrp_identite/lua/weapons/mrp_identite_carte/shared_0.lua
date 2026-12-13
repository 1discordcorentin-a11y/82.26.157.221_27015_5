-- oink.industries
-- lua source: addons/mrp_identite/lua/weapons/mrp_identite_carte/shared.lua











if SERVER then
	AddCSLuaFile()
end

SWEP.Base         = "weapon_base"
SWEP.PrintName    = "Carte d'identité"
SWEP.Author       = "ModernlyRP"
SWEP.Purpose      = "Vos papiers."
SWEP.Instructions = "Clic gauche : présenter. Clic droit : consulter."
SWEP.Category     = "ModernlyRP"

SWEP.Spawnable     = false
SWEP.AdminOnly     = false
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false
SWEP.Slot          = 5
SWEP.SlotPos       = 0
SWEP.HoldType      = "pistol"

 
SWEP.ViewModel  = ""
SWEP.WorldModel = ""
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

 
function SWEP:Equip(owner)
	if CLIENT then return end
	if MRP_Identite and MRP_Identite.PushOwn then MRP_Identite.PushOwn(owner) end
end

 
function SWEP:ShouldDropOnDie() return false end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)

	if not CLIENT or not IsFirstTimePredicted() then return end

	net.Start("mrp_identite.Present")
	net.SendToServer()
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)

	if not CLIENT or not IsFirstTimePredicted() then return end

	if MRP_Identite and MRP_Identite.OpenOwn then MRP_Identite.OpenOwn() end
end

function SWEP:Reload() end

if SERVER then return end

 
function SWEP:DrawHUD()
	if MRP.Overlay and MRP.Overlay.Active() then return end
	if MRP_Identite.PaintHeld then MRP_Identite.PaintHeld() end
end

