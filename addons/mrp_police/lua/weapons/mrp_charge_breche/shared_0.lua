-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_charge_breche/shared.lua





















SWEP.PrintName = "Charge de brèche"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche maintenu sur une porte : poser la charge."
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 4
SWEP.SlotPos = 7
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true

SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/jqueary/objects/phone_c4.mdl"
SWEP.ViewModelFOV = 58
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "mrp_breche"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.MRPPortee = 72        
SWEP.MRPCharge = "mrp_charge_posee"

function SWEP:SetupDataTables()
	self:NetworkVar("Float", 0, "PoseDebut")    
	self:NetworkVar("Entity", 0, "PosePorte")
end

function SWEP:Initialize()
	self:SetHoldType("slam")
end

 
function SWEP:Charges()
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return 0 end

	return owner:GetAmmoCount(self.Primary.Ammo)
end

 
 
 
function SWEP:Cible()
	local owner = self:GetOwner()
	if not IsValid(owner) then return nil end

	local start = owner:GetShootPos()
	local tr = util.TraceLine({
		start = start,
		endpos = start + owner:GetAimVector() * self.MRPPortee,
		filter = owner,
	})

	local ent = tr.Entity
	if not IsValid(ent) or not ent.isDoor or not ent:isDoor() then return nil, tr end

	return ent, tr
end

 
 
 
function SWEP:RefusVisible(porte)
	if self:Charges() <= 0 then return "Plus de charge : ravitaillez-vous à l'armurerie." end
	if not IsValid(porte) then return "Visez une porte, de près." end
	if porte:GetNW2Bool("MRPBreche", false) then return "Cette porte a déjà sauté." end
	if IsValid(porte:GetNW2Entity("MRPBrecheCharge")) then return "Une charge est déjà posée." end
	if porte:getKeysNonOwnable() and not porte:getKeysDoorGroup() then return "Cette porte ne se force pas." end
	if not porte:isKeysOwned() and not porte:getKeysDoorGroup() then return "Cette porte n'est à personne : inutile." end

	return nil
end

 
 
 
 
function SWEP:Placement(tr)
	local n = tr.HitNormal
	local ang = n:Angle()
	ang.p = ang.p + 90  

	return tr.HitPos + n * 0.3, ang
end

local ACT_IDLE_MUR = ACT_SLAM_STICKWALL_ND_IDLE or ACT_VM_IDLE

function SWEP:Deploy()
	self:SendWeaponAnim(ACT_SLAM_THROW_ND_DRAW or ACT_VM_DRAW)
	self:SetPoseDebut(0)

	local vm = IsValid(self:GetOwner()) and self:GetOwner():GetViewModel()
	local duree = IsValid(vm) and vm:SequenceDuration() or 1

	self.mrpVers = CurTime() + duree
	self:SetNextPrimaryFire(CurTime() + math.min(duree, 0.8))

	return true
end

function SWEP:Holster()
	self:SetPoseDebut(0)
	return true
end

 
function SWEP:MRPAnimations()
	if not self.mrpVers or CurTime() < self.mrpVers then return end

	if not self.mrpMur then
		self.mrpMur = true
		self:SendWeaponAnim(ACT_SLAM_THROW_TO_STICKWALL_ND or ACT_VM_IDLE)

		local vm = self:GetOwner():GetViewModel()
		self.mrpVers = CurTime() + (IsValid(vm) and vm:SequenceDuration() or 1)
		return
	end

	self.mrpVers = nil
	self:SendWeaponAnim(ACT_IDLE_MUR)
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

