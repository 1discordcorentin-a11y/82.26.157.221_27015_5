-- oink.industries
-- lua source: addons/mrp_fentanyl/lua/weapons/mrp_fentanyl_naloxone.lua
AddCSLuaFile()











SWEP.PrintName = "Naloxone"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Instructions = "Clic gauche en visant une personne en overdose."
SWEP.Spawnable = false
SWEP.AdminOnly = true

 
 
 
 
 
SWEP.ViewModel = "models/medicmod/syringe/v_syringe.mdl"
SWEP.WorldModel = "models/modernlyrp/fentanyl/naloxone_spray.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 62
SWEP.HoldType = "pistol"

SWEP.Slot = 4
SWEP.SlotPos = 6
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
	self:SendWeaponAnim(ACT_VM_IDLE)
	return true
end

function SWEP:SecondaryAttack() end

 
 
function SWEP:FireAnimationEvent()
	return true
end

 
 
function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	if SERVER and MRP_Fentanyl and MRP_Fentanyl.UseNaloxone then MRP_Fentanyl.UseNaloxone(self:GetOwner(), self) end
end

if CLIENT then
	local MODEL = "models/modernlyrp/fentanyl/naloxone_spray.mdl"

	 
	 
	local VM_POS, VM_ANG, VM_SCALE = Vector(-1.717, -9.230, -0.079), Angle(37.46, 170.62, 91.85), 1.2

	 
	local HAND_POS, HAND_ANG = Vector(3.894, -2.665, -2.068), Angle(-6.64, -137.58, 12.64)

	local function objet(self)
		local mdl = self.MRPSpray

		if not IsValid(mdl) then
			mdl = ClientsideModel(MODEL, RENDERGROUP_OPAQUE)
			if not IsValid(mdl) then return end

			mdl:SetNoDraw(true)
			self.MRPSpray = mdl
		end

		return mdl
	end

	local function poser(mdl, pos, ang, scale)
		mdl:SetPos(pos)
		mdl:SetAngles(ang)
		mdl:SetModelScale(scale, 0)
		mdl:SetupBones()
		mdl:DrawModel()
	end

	 
	 
	function SWEP:PreDrawViewModel()
		render.SetBlend(0)
	end

	function SWEP:ViewModelDrawn(vm)
		render.SetBlend(1)

		local bone = vm:LookupBone("syringe")
		local m = bone and vm:GetBoneMatrix(bone)
		local mdl = objet(self)

		if not (m and mdl) then return end

		local pos, ang = LocalToWorld(VM_POS, VM_ANG, m:GetTranslation(), m:GetAngles())

		poser(mdl, pos, ang, VM_SCALE)
	end

	function SWEP:PostDrawViewModel()
		render.SetBlend(1)
	end

	function SWEP:DrawWorldModel()
		local owner = self:GetOwner()

		if not IsValid(owner) then
			self:DrawModel()
			return
		end

		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and owner:GetBoneMatrix(bone)
		local mdl = objet(self)

		if not (m and mdl) then return end

		local pos, ang = LocalToWorld(HAND_POS, HAND_ANG, m:GetTranslation(), m:GetAngles())

		poser(mdl, pos, ang, 1)
	end

	function SWEP:OnRemove()
		if IsValid(self.MRPSpray) then self.MRPSpray:Remove() end
	end
end

