-- oink.industries
-- lua source: addons/mrp_inventory/lua/weapons/mrp_inventory_staff/shared.lua











if SERVER then
	AddCSLuaFile()
end

SWEP.Base      = "weapon_base"
SWEP.PrintName = "Fouille (équipe)"
SWEP.Author    = "ModernlyRP"
SWEP.Purpose   = "Voir et retirer ce qu'un joueur porte."
SWEP.Instructions = "Clic gauche : fouiller le joueur visé. Clic droit : choisir un joueur."
SWEP.Category  = "ModernlyRP"

SWEP.Spawnable      = true
SWEP.AdminOnly      = true
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = true
SWEP.Slot           = 5
SWEP.SlotPos        = 8
SWEP.HoldType       = "normal"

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

function SWEP:Cool()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	self:SetNextSecondaryFire(CurTime() + 0.5)
end

function SWEP:PrimaryAttack()
	self:Cool()

	if not CLIENT or not IsFirstTimePredicted() then return end
	if MRP_Inventory and MRP_Inventory.Staff and MRP_Inventory.Staff.OpenAimed then
		MRP_Inventory.Staff.OpenAimed()
	end
end

function SWEP:SecondaryAttack()
	self:Cool()

	if not CLIENT or not IsFirstTimePredicted() then return end
	if MRP_Inventory and MRP_Inventory.Staff and MRP_Inventory.Staff.OpenChoose then
		MRP_Inventory.Staff.OpenChoose()
	end
end

function SWEP:Reload() end

if CLIENT then
	function SWEP:DrawHUD() end
end

