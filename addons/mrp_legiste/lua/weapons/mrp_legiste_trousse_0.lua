-- oink.industries
-- lua source: addons/mrp_legiste/lua/weapons/mrp_legiste_trousse.lua
AddCSLuaFile()











SWEP.PrintName = "Trousse du légiste"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Regardez un indice et maintenez {touche:+use} : prélever, mettre sous scellés, examiner."
if CLIENT and MRP and MRP.Keys and MRP.Keys.Fill then SWEP.Instructions = MRP.Keys.Fill(SWEP.Instructions) end
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/sterling/c_enhanced_firstaidkit.mdl"
SWEP.WorldModel = "models/sterling/w_enhanced_firstaidkit.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.HoldType = "slam"

SWEP.Slot = 1
SWEP.SlotPos = 7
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
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
	if IsValid(vm) then vm:SendViewModelMatchingSequence(vm:LookupSequence("draw") or 0) end
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)
end

function SWEP:Reload() end

 
 
if CLIENT then
	function SWEP:GetViewModelPosition(pos, ang)
		pos = pos - ang:Up() * 11 + ang:Right() * 7 - ang:Forward() * 3
		ang:RotateAroundAxis(ang:Right(), 18)
		return pos, ang
	end
end

