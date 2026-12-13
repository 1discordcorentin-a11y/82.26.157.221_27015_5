-- oink.industries
-- lua source: addons/mrp_glide/lua/weapons/mrp_glide_jerrycan/shared.lua
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

SWEP.PrintName = "Jerrycan"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Purpose = "Vise une pompe pour le remplir, un véhicule pour le vider, et maintiens le clic gauche."
SWEP.Instructions = "Clic gauche maintenu"

SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 5
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

 
 
 
SWEP.WorldModel = "models/props_junk/gascan001a.mdl"

 
 
 
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.HoldType = "normal"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:SetupDataTables()
	 
	self:NetworkVar( "Float", 0, "Litres" )

	 
	 
	self:NetworkVar( "Bool", 0, "Pouring" )
end

function SWEP:Initialize()
	self:SetHoldType( self.HoldType )
end

function SWEP:Capacity()
	local J = MRP_Glide and MRP_Glide.Jerrycan
	return J and J.Capacity() or 20
end

function SWEP:PrimaryAttack()
	 
	 
	self:SetNextPrimaryFire( CurTime() + 0.05 )

	if SERVER then self:Flow() end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

 
 
function SWEP:ShouldDropOnDie() return false end

