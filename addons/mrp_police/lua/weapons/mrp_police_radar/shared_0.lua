-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_police_radar/shared.lua

















SWEP.PrintName = "Radar de vitesse"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche maintenu : mesurer. Clic droit : verrouiller. R : limite suivante."
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 1
SWEP.SlotPos = 8
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_smg1.mdl"
SWEP.WorldModel = "models/modernlyrp/police/lidar.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands = true
SWEP.HoldType = "pistol"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DeployTime = 0.6     

local R = MRP_Radar

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Speed")            
	self:NetworkVar("Int", 1, "Dist")             
	self:NetworkVar("Int", 2, "Limit")            
	self:NetworkVar("Int", 3, "LockSpeed")
	self:NetworkVar("Int", 4, "LockLimit")
	self:NetworkVar("Int", 5, "LockDist")
	self:NetworkVar("Float", 0, "MeasAt")         
	self:NetworkVar("Float", 1, "LockAt")         
	self:NetworkVar("Float", 2, "DeployAt")
	self:NetworkVar("Float", 3, "PullAt")         
	self:NetworkVar("Entity", 0, "Target")
	self:NetworkVar("Entity", 1, "LockDriver")
	self:NetworkVar("Entity", 2, "LockVeh")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)

	if SERVER then
		self:SetSpeed(-1)
		self:SetDist(-1)
		self:SetLimit(R and R.DefaultLimit and R.DefaultLimit() or 50)
	end
end

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetDeployAt(CurTime())
	self:SetNextPrimaryFire(CurTime() + self.DeployTime)
	self:SetNextSecondaryFire(CurTime() + self.DeployTime)

	if SERVER then
		self:SetSpeed(-1)
		self:SetTarget(NULL)

		 
		if R and R.NearestLimit then self:SetLimit(R.NearestLimit(self:GetLimit() > 0 and self:GetLimit() or R.DefaultLimit())) end

		self:EmitSound("MRPRadar.On")
	end

	return true
end

function SWEP:Holster()
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + (R and R.MeasureDelay or 0.25))
	self:SetPullAt(CurTime())

	if SERVER and R and R.Measure then R.Measure(self) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.4)

	if SERVER and R and R.ToggleLock then R.ToggleLock(self) end
end

function SWEP:Reload()
	local owner = self:GetOwner()

	if not IsValid(owner) or not owner:KeyPressed(IN_RELOAD) then return end
	if CurTime() < self:GetDeployAt() + self.DeployTime then return end

	if SERVER and R and R.CycleLimit then R.CycleLimit(self) end
end

 
function SWEP:Live()
	return CurTime() - self:GetMeasAt() < (R and R.Fresh or 0.6)
end

 
 
function SWEP:Shown()
	if self:GetLockAt() > 0 then
		return self:GetLockSpeed(), self:GetLockDist(), self:GetLockLimit(), true
	end

	if self:Live() then return self:GetSpeed(), self:GetDist(), self:GetLimit(), false end

	return -1, -1, self:GetLimit(), false
end

