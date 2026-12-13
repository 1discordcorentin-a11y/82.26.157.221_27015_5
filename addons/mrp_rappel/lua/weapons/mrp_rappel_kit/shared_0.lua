-- oink.industries
-- lua source: addons/mrp_rappel/lua/weapons/mrp_rappel_kit/shared.lua
























SWEP.PrintName = "Kit de rappel"
SWEP.Author = "ModernlyRP"
SWEP.Instructions = "Clic gauche : poser la corde ou tirer le grappin. Clic droit : récupérer sa corde."
SWEP.Category = "ModernlyRP"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 8







SWEP.ViewModel = "models/weapons/c_smg1.mdl"
SWEP.WorldModel = "models/modernlyrp/lanceurs/grappin.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 56
 
SWEP.HoldType = "shotgun"

 
 
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

 
SWEP.GrappleDelay = 2.5

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "HoldStart")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldStart(0)
	self:SendWeaponAnim(ACT_VM_DRAW)
	return true
end

function SWEP:Holster()
	self:SetHoldStart(0)
	return true
end

 
function SWEP:HoldProgress()
	local t = self:GetHoldStart()
	if t <= 0 then return 0 end
	return math.Clamp((CurTime() - t) / MRP_Rappel.PlaceHold(), 0, 1)
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) or MRP_Rappel.On(owner) then return end

	local t = MRP_Rappel.KitTarget(owner)
	if not t or t.mode ~= 2 or owner.mrpRapHoldLock then return end

	 
	self:SetNextPrimaryFire(CurTime() + self.GrappleDelay)
	owner.mrpRapHoldLock = true
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	owner:SetAnimation(PLAYER_ATTACK1)
	if SERVER then MRP_Rappel.Place(owner) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.6)
	if SERVER then MRP_Rappel.Retrieve(self:GetOwner()) end
end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	 
	if SERVER then
		local loaded = MRP_Rappel.OwnRope(owner) == nil and 1 or 0
		if self:Clip1() ~= loaded then self:SetClip1(loaded) end
	end

	 
	if not owner:KeyDown(IN_ATTACK) then owner.mrpRapHoldLock = nil end

	 
	local holding = owner:KeyDown(IN_ATTACK) and not owner.mrpRapHoldLock and not MRP_Rappel.On(owner)
	local t = holding and MRP_Rappel.KitTarget(owner)

	if not t or t.mode ~= 1 then
		if SERVER and self:GetHoldStart() > 0 then self:SetHoldStart(0) end
		return
	end

	if not SERVER then return end

	if self:GetHoldStart() <= 0 then
		self:SetHoldStart(CurTime())
		owner:EmitSound("mrp_rappel/mousqueton_" .. math.random(1, 3) .. ".wav", 60, 110, 0.6)
	elseif self:HoldProgress() >= 1 then
		self:SetHoldStart(0)
		self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
		MRP_Rappel.Place(owner)
		self:SetNextPrimaryFire(CurTime() + 1)
		owner.mrpRapHoldLock = true
	end
end

 
function SWEP:Reload() end

 
 
function SWEP:FireAnimationEvent()
	return true
end

