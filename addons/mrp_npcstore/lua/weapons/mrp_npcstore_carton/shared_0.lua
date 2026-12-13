-- oink.industries
-- lua source: addons/mrp_npcstore/lua/weapons/mrp_npcstore_carton/shared.lua








SWEP.PrintName = "Carton"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Purpose = "Remettre des articles en rayon."
SWEP.Instructions = ("%s maintenu devant un étalage de votre boutique : le remplir."):format(
	CLIENT and MRP and MRP.Keys and MRP.Keys.Bind("+use") or "E")
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 1
SWEP.SlotPos = 7

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize()
	self:SetHoldType("duel")
end

 
function SWEP:Articles()
	local ply = self:GetOwner()

	return IsValid(ply) and ply:GetNW2Int("mrp_npcstore_carton", 0) or 0
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 1)
end

function SWEP:Reload() end

