-- oink.industries
-- lua source: addons/mrp_construction/lua/weapons/mrp_construction_inspecteur.lua











AddCSLuaFile()

SWEP.PrintName = "Inspection des fading doors"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : voir à quoi est reliée la fading door, le keypad ou le bouton visé."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54

SWEP.Slot = 5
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

function SWEP:Initialize()
	self:SetHoldType("pistol")
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.75)
	if CLIENT or not IsFirstTimePredicted() then return end

	local ply = self:GetOwner()
	local C = MRP_Construction
	if not (IsValid(ply) and C and C.EnvoyerLiens) then return end
	if not MRP.RequireAccess(ply, C.PRIV_INSPECTER) then return end

	C.EnvoyerLiens(ply)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

