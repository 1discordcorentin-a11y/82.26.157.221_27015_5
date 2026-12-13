-- oink.industries
-- lua source: addons/mrp_tabac/lua/weapons/weapon_mrp_vape/shared.lua













SWEP.Base = "weapon_base"
SWEP.PrintName = "Vape XROS 2"
SWEP.Category = "ModernlyRP - Tabac"
SWEP.Instructions = "Clic gauche : tirer - R : à la bouche - Pod vide : E sur un pod neuf"
SWEP.Spawnable = false
SWEP.IconOverride = "entities/weapon_interactive_vape.png"
SWEP.Slot = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.UseHands = false
SWEP.ViewModel = "models/weapons/c_arms_citizen.mdl"
SWEP.WorldModel = "models/interactive_vape/xros.mdl"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.VapeSkin = 0
SWEP.MRPVape = true

local V = MRP_Tabac.Vape

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Liquid")
	self:NetworkVar("Float", 1, "MouthAt")
	self:NetworkVar("Float", 2, "ButtonAmount")
	self:NetworkVar("Float", 3, "MouthLift")
	self:NetworkVar("Float", 4, "InsertAt")
	self:NetworkVar("Bool", 0, "Drawing")
	self:NetworkVar("Bool", 1, "ButtonPressed")
	self:NetworkVar("Bool", 2, "InMouth")
	self:NetworkVar("Bool", 3, "Inserting")
end

function SWEP:Initialize()
	self:SetModel(self.WorldModel)
	self:SetHoldType("normal")

	if SERVER then self:InitServer() end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.2)
end

