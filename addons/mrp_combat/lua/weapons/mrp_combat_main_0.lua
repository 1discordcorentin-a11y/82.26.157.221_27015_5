-- oink.industries
-- lua source: addons/mrp_combat/lua/weapons/mrp_combat_main.lua
AddCSLuaFile()

 
 
 
 
 
 
 
 
 
 

SWEP.PrintName = "Main"
SWEP.Author = "ModernlyRP"
SWEP.Purpose = "Les mains libres."
SWEP.Category = "ModernlyRP"

SWEP.Spawnable = false
SWEP.AdminSpawnable = false

 
SWEP.Slot = 0
SWEP.SlotPos = 0

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

 
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

 
function SWEP:Initialize()
	self:SetHoldType( "normal" )
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end

function SWEP:DrawWorldModel() end
function SWEP:ShouldDrawViewModel() return false end

 
function SWEP:OnDrop()
	if SERVER then self:Remove() end
end

