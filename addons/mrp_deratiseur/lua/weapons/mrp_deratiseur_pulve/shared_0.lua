-- oink.industries
-- lua source: addons/mrp_deratiseur/lua/weapons/mrp_deratiseur_pulve/shared.lua












local B = MRP_Deratiseur

SWEP.PrintName = "Pulvérisateur"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche : poison (cafards) - Clic droit : tapette (rats), ou la ramasser - R : intervention suivante"
SWEP.Spawnable = false
SWEP.AdminOnly = true

 
 
 
 
 
 
local M = B and B.Models and B.Models.sprayer
SWEP.MRPSprayModel = M and B.HandsViewModel and B.PickModel(M.final, nil) or nil
if SWEP.MRPSprayModel then
	SWEP.ViewModel = B.HandsViewModel.model
	SWEP.WorldModel = SWEP.MRPSprayModel
	SWEP.MRPHiddenVM = true
else
	SWEP.ViewModel = "models/weapons/c_bugbait.mdl"
	SWEP.WorldModel = M and M.placeholder or "models/weapons/w_bugbait.mdl"
end
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.HoldType = "pistol"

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
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.SprayStep = 0.1

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "Tank")
	self:NetworkVar("Float", 1, "LastSpray")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	self:SetTank(100)
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

 
 
function SWEP:FireAnimationEvent()
	return true
end

function SWEP:IsSpraying()
	return CurTime() - self:GetLastSpray() < 0.2
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + self.SprayStep)

	if self:GetTank() <= 0 then
		if IsFirstTimePredicted() then self:EmitSound("Weapon_Pistol.Empty") end
		self:SetNextPrimaryFire(CurTime() + 0.5)
		return
	end

	 
	 
	self:SetLastSpray(CurTime())

	local drain = B and B.Num and B.Num("tank_drain") or 18
	self:SetTank(math.max(0, self:GetTank() - drain * self.SprayStep))

	if SERVER and self.ServerSpray then self:ServerSpray(self.SprayStep) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.6)
	if SERVER and self.ServerTrap then self:ServerTrap() end
end

function SWEP:Reload()
	if SERVER and self.ServerRadio then self:ServerRadio() end
end

function SWEP:Think()
	if not self:IsSpraying() and CurTime() - self:GetLastSpray() > 1 and self:GetTank() < 100 then
		local refill = B and B.Num and B.Num("tank_refill") or 14
		self:SetTank(math.min(100, self:GetTank() + refill * FrameTime()))
	end

	if SERVER and self.ServerThink then self:ServerThink() end
	if CLIENT and self.ClientThink then self:ClientThink() end
end

function SWEP:Holster()
	if SERVER and self.StopLoop then self:StopLoop() end
	return true
end

function SWEP:OnRemove()
	if SERVER and self.StopLoop then self:StopLoop() end
end

