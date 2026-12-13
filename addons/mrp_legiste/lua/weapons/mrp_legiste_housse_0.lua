-- oink.industries
-- lua source: addons/mrp_legiste/lua/weapons/mrp_legiste_housse.lua
AddCSLuaFile()










SWEP.PrintName = "Housse mortuaire"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Sur le corps d'une scène relevée, maintenez {touche:+use}."
if CLIENT and MRP and MRP.Keys and MRP.Keys.Fill then SWEP.Instructions = MRP.Keys.Fill(SWEP.Instructions) end
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_arms_animations.mdl"
SWEP.WorldModel = "models/props_junk/garbage_bag001a.mdl"
SWEP.UseHands = false
SWEP.HoldType = "slam"

SWEP.Slot = 1
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize() self:SetHoldType(self.HoldType) end
function SWEP:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 0.5) end
function SWEP:SecondaryAttack() self:SetNextSecondaryFire(CurTime() + 0.5) end
function SWEP:Reload() end
function SWEP:ShouldDrawViewModel() return false end

