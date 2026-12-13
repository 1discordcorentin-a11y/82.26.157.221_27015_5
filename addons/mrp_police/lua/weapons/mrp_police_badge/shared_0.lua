-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_police_badge/shared.lua











if SERVER then
	AddCSLuaFile()
end

SWEP.Base         = "weapon_base"
SWEP.PrintName    = "Badge de police"
SWEP.Author       = "ModernlyRP"
SWEP.Purpose      = "Votre carte professionnelle du R.P.D."
SWEP.Instructions = "Clic gauche : présenter. Clic droit : regarder."
SWEP.Category     = "ModernlyRP"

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
	if MRP_Agent and MRP_Agent.PousserBadge then MRP_Agent.PousserBadge(owner) end
end

 
function SWEP:ShouldDropOnDie() return false end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)

	if not CLIENT or not IsFirstTimePredicted() then return end

	net.Start("mrp_agent.Presenter")
	net.SendToServer()
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)

	if not CLIENT or not IsFirstTimePredicted() then return end

	if MRP_Agent and MRP_Agent.OuvrirMonBadge then MRP_Agent.OuvrirMonBadge() end
end

function SWEP:Reload() end

if SERVER then return end

 
function SWEP:DrawHUD()
	if MRP.Overlay and MRP.Overlay.Active() then return end
	if MRP_Agent and MRP_Agent.PeindreEnMain then MRP_Agent.PeindreEnMain() end
end

