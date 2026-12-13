-- oink.industries
-- lua source: addons/mrp_police/lua/weapons/mrp_police_drone_remote.lua
AddCSLuaFile()






















SWEP.PrintName = "Drone d'intervention"
SWEP.Author = "ModernlyRP"
SWEP.Category = "ModernlyRP"
SWEP.Purpose = "Reconnaissance avant l'assaut."
SWEP.Instructions = "Clic gauche : lancer le drone ou reprendre le flux. Clic droit : ramasser le drone."

SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.ViewModel = "models/zerochain/props_growop2/zgo2_tablet_vm.mdl"
SWEP.WorldModel = "models/modernlyrp/police/telecommande_drone.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 90
SWEP.HoldType = "slam"

SWEP.Slot = 4
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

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

function SWEP:DroneOut()
	return MRP_Drone.GetDeployed(self:GetOwner()) ~= nil
end

 
 
function SWEP:PlayAnim(act, idle)
	self:SendWeaponAnim(act)

	local owner = self:GetOwner()
	local vm = IsValid(owner) and owner:GetViewModel()

	self.IdleAct = idle
	self.IdleAt = CurTime() + ((IsValid(vm) and vm:SequenceDuration()) or 0.5)
end

function SWEP:IdleAnim()
	return ACT_VM_IDLE
end

function SWEP:Deploy()
	self.WasOut = self:DroneOut()
	self:PlayAnim(ACT_VM_DRAW, self:IdleAnim())

	return true
end

function SWEP:Holster()
	 
	if MRP_Drone.GetPiloted(self:GetOwner()) then return false end

	self.IdleAt = nil

	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	self:SetNextSecondaryFire(CurTime() + 0.6)

	local owner = self:GetOwner()
	if not IsValid(owner) or MRP_Drone.GetPiloted(owner) then return end

	local drone = MRP_Drone.GetDeployed(owner)

	if drone then
		self:PlayAnim(ACT_VM_IDLE, ACT_VM_IDLE)

		if SERVER then MRP_Drone.EnterFeed(owner, drone) end

		return
	end

	if SERVER then
		if MRP_Drone.Deploy(owner) then
			owner:SetAnimation(PLAYER_ATTACK1)
			self:PlayAnim(ACT_VM_IDLE, ACT_VM_IDLE)
		end
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.8)

	local owner = self:GetOwner()
	if not IsValid(owner) or MRP_Drone.GetPiloted(owner) then return end

	local drone = MRP_Drone.GetDeployed(owner)
	if not drone then return end

	if SERVER then MRP_Drone.Stow(owner, drone) end
end

function SWEP:Reload() end

function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	 
	 
	 
	local out = self:DroneOut()

	if out ~= self.WasOut then
		self.WasOut = out

		if not self.IdleAt then
			self:PlayAnim(ACT_VM_IDLE, self:IdleAnim())
		end
	end

	if self.IdleAt and CurTime() >= self.IdleAt then
		local act = self.IdleAct
		self.IdleAt = nil

		 
		if self.IdleNext then
			local nextAct = self.IdleNext
			self.IdleNext = nil
			self:PlayAnim(act, nextAct)
		else
			self:SendWeaponAnim(act or self:IdleAnim())
		end
	end
end

function SWEP:OnRemove()
	if CLIENT and IsValid(self.MRPTelecommande) then self.MRPTelecommande:Remove() end

	if SERVER then
		local owner = self:GetOwner()

		if IsValid(owner) and owner.MRPDronePiloting then
			MRP_Drone.ExitFeed(owner)
		end

		 
		 
		 
		if IsValid(owner) then
			local class = self:GetClass()

			timer.Simple(0, function()
				if not IsValid(owner) or owner:HasWeapon(class) then return end

				local drone = MRP_Drone.GetDeployed and MRP_Drone.GetDeployed(owner)
				if drone then MRP_Drone.Stow(owner, drone, true) end
			end)
		end
	end
end

SWEP.OnDrop = SWEP.OnRemove

if CLIENT then
	function SWEP:DrawHUD()
		if MRP_Drone.DrawSatchel then MRP_Drone.DrawSatchel(self) end
	end

	 
	 
	local HAND_POS = Vector(5.864, -6.511, 1.341)
	local HAND_ANG = Angle(-59.37, -163.95, -145.04)

	 
	local VM_UP, VM_FWD = 3, 1

	local function objet(self)
		local mdl = self.MRPTelecommande

		if not IsValid(mdl) then
			mdl = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
			if not IsValid(mdl) then return end

			mdl:SetNoDraw(true)
			self.MRPTelecommande = mdl
		end

		return mdl
	end

	function SWEP:DrawWorldModel(flags)
		local owner = self:GetOwner()

		if not IsValid(owner) then
			self:DrawModel(flags)
			return
		end

		local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = bone and owner:GetBoneMatrix(bone)
		local mdl = objet(self)

		if not (m and mdl) then return end

		local pos, ang = LocalToWorld(HAND_POS, HAND_ANG, m:GetTranslation(), m:GetAngles())

		mdl:SetPos(pos)
		mdl:SetAngles(ang)
		mdl:SetupBones()
		mdl:DrawModel()
	end

	 
	function SWEP:PostDrawViewModel()
		MRP_Police.RetablirModeleVue()
	end

	function SWEP:GetViewModelPosition(pos, ang)
		return pos + ang:Up() * VM_UP + ang:Forward() * VM_FWD, ang
	end

	 
	 
	function SWEP:PreDrawViewModel(vm)
		if MRP_Drone.GetPiloted(self:GetOwner()) then return true end

		MRP_Police.MasquerModeleVue()
	end

	function SWEP:ViewModelDrawn(vm)
		MRP_Police.RetablirModeleVue()

		local bone = vm:LookupBone("tablet_main")
		local m = bone and vm:GetBoneMatrix(bone)
		local mdl = objet(self)

		if not (m and mdl) then return end

		mdl:SetPos(m:GetTranslation())
		mdl:SetAngles(m:GetAngles())
		mdl:SetupBones()
		mdl:DrawModel()
	end
end

