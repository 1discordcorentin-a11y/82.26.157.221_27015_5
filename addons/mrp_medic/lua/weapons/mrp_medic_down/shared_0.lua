-- oink.industries
-- lua source: addons/mrp_medic/lua/weapons/mrp_medic_down/shared.lua







AddCSLuaFile()

SWEP.PrintName    = "À terre"
SWEP.Author       = "ModernlyRP"
SWEP.Category     = "ModernlyRP"
SWEP.Spawnable    = false
SWEP.AdminOnly    = true

SWEP.Slot    = 5
SWEP.SlotPos = 9

 
SWEP.ViewModel    = "models/weapons/c_arms.mdl"
SWEP.WorldModel   = ""
SWEP.UseHands     = false
SWEP.DrawAmmo      = false
SWEP.DrawCrosshair = false

SWEP.Primary.ClipSize    = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic   = false
SWEP.Primary.Ammo        = "none"

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

function SWEP:Initialize() self:SetHoldType("normal") end
function SWEP:ShouldDropOnDie() return false end
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:DrawWorldModel() end
function SWEP:PreDrawViewModel() return true end

