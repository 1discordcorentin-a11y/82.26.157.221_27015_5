-- oink.industries
-- lua source: addons/mrp_gps/lua/weapons/mrp_gps_tracker_hand/shared.lua








SWEP.PrintName = "Traceur GPS"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche tenu au contact d'un véhicule : poser le traceur."
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

 
 
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/modernlyrp/gps/tracker.mdl"    
SWEP.ViewModelFOV = 54
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Charges")
	self:NetworkVar("Float", 0, "PoseEnd")    
	self:NetworkVar("Float", 1, "PoseLen")
end

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.2)

	if SERVER and self:GetPoseEnd() <= 0 then self:StartPose() end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

