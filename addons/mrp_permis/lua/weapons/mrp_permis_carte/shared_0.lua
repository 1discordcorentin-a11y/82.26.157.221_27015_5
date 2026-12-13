-- oink.industries
-- lua source: addons/mrp_permis/lua/weapons/mrp_permis_carte/shared.lua

















if SERVER then
	AddCSLuaFile()
end

SWEP.Base      = "weapon_base"
SWEP.PrintName = "Permis de conduire"
SWEP.Author    = "ModernlyRP"
SWEP.Purpose   = "Votre carte de permis."
SWEP.Instructions = "Clic gauche : présenter. Clic droit : consulter."
SWEP.Category  = "ModernlyRP"

SWEP.Spawnable     = false
SWEP.AdminOnly     = false
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false
SWEP.Slot          = 5
SWEP.SlotPos       = 1
 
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
	if not IsValid(owner) or not MRP_Permis.StampCard then return end

	MRP_Permis.StampCard(owner)
end

 
function SWEP:ShouldDropOnDie() return false end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)

	if not IsFirstTimePredicted() then return end
	if not CLIENT then return end

	net.Start("mrp_permis.Present")
	net.SendToServer()
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)

	if not IsFirstTimePredicted() then return end
	if not CLIENT then return end

	if MRP_Permis and MRP_Permis.OpenCard then MRP_Permis.OpenCard() end
end

function SWEP:Reload() end

if SERVER then return end

 
 
 
 
 
 
 

function SWEP:DrawHUD()
	if MRP.Overlay and MRP.Overlay.Active() then return end
	if not MRP_Permis.PaintHeldCard then return end

	MRP_Permis.PaintHeldCard()
end










