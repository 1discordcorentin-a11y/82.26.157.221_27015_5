-- oink.industries
-- lua source: addons/mrp_legiste/lua/weapons/mrp_legiste_appareil.lua
AddCSLuaFile()











SWEP.PrintName = "Appareil photo du légiste"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Visez un indice et maintenez le clic gauche. Clic droit : zoom."
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_arms_animations.mdl"
SWEP.WorldModel = "models/MaxOfS2D/camera.mdl"
SWEP.UseHands = false
SWEP.HoldType = "camera"

SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

 
function SWEP:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 0.2) end
function SWEP:SecondaryAttack() self:SetNextSecondaryFire(CurTime() + 0.2) end
function SWEP:Reload() end

function SWEP:ShouldDrawViewModel() return false end

if CLIENT then
	 
	function SWEP:TranslateFOV(fov)
		local ply = self:GetOwner()
		if IsValid(ply) and ply:KeyDown(IN_ATTACK2) then return fov * 0.5 end
		return fov
	end

	function SWEP:AdjustMouseSensitivity()
		local ply = self:GetOwner()
		if IsValid(ply) and ply:KeyDown(IN_ATTACK2) then return 0.5 end
	end
end

