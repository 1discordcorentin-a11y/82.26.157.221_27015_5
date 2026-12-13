-- oink.industries
-- lua source: addons/tfa_simple_grenades_3788968158/lua/weapons/weapon_bgrenade_base/shared.lua
DEFINE_BASECLASS("tfa_nade_base")

if SERVER then
	AddCSLuaFile()
end

SWEP.Base = "tfa_nade_base"
SWEP.PrintName = "frag"
SWEP.Author = "chorniy"
SWEP.Spawnable = false
SWEP.AdminOnly = false
SWEP.ShowWorldModel = true

SWEP.WorldModelOffset = {
	Pos = {Up = 3, Right = 2, Forward = 5},
	Ang = {Up = 0, Right = 0, Forward = 0},
	Scale = 1
}

SWEP.ViewModel = "models/weapons/c_frag.mdl"
SWEP.WorldModel = "models/weapons/w_grenade.mdl"
SWEP.UseHands = true
SWEP.HoldType = "grenade"

 
 
 
 
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "Grenade"
SWEP.Primary.Damage = -1
SWEP.Primary.NumShots = 1
SWEP.Primary.Force = -1
SWEP.Primary.Recoil = 0
SWEP.Primary.RPM = 600
SWEP.Primary.Spread = 0
SWEP.Primary.IronAccuracy = 0
SWEP.Primary.Range = -1
SWEP.Primary.RangeFalloff = -1
SWEP.Primary.DamageType = DMG_BLAST

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "None"

 
 
 
SWEP.ThrowSpeedHigh = 1200
SWEP.ThrowSpeedLow = 630
SWEP.ThrowLiftHigh = 220
SWEP.ThrowLiftLow = 140

SWEP.GrenadeEntity = nil    
SWEP.SpoonModel = nil       

 
SWEP.Attachments = {}

SWEP.AnimSequences = {
	pullpin_high = "pullbackhigh",
	pullpin_low  = "pullbacklow",
	throw        = "throw",
	throw_low    = "lowthrow",
	draw         = "base_draw",
	idle         = "base_idle"
}

 
function SWEP:Deploy()
	if not self.HasInitialized then
		self:Initialize()
	end
	return BaseClass.Deploy(self)
end

function SWEP:HasRecoilLUT()
	if not self.Primary_TFA then return false end
	return BaseClass.HasRecoilLUT(self)
end

function SWEP:IsEmpty1()
	local clipsize = self:GetStatL("Primary.ClipSize")
	if not clipsize then return true end
	if clipsize > 0 then return self:Clip1() == 0 end
	return self:Ammo1() == 0
end

 
function SWEP:PlayNadeSequence(name)
	if not self:OwnerIsValid() then return end
	local vm = self:GetOwner():GetViewModel()
	if not IsValid(vm) then return end

	local seq = vm:LookupSequence(name)
	if seq and seq >= 0 then
		vm:SendViewModelMatchingSequence(seq)
	end
end

function SWEP:ChooseDrawAnim()
	self:PlayNadeSequence(self.AnimSequences.draw or "base_draw")
	return true, ACT_VM_DRAW
end

function SWEP:ChoosePullAnim()
	if not self:OwnerIsValid() then return end
	if self:GetOwner():IsPlayer() then
		self:GetOwner():SetAnimation(PLAYER_RELOAD)
	end
	local underhanded = self:GetNW2Bool("Underhanded", false)
	local key = underhanded and "pullpin_low" or "pullpin_high"
	self:PlayNadeSequence(self.AnimSequences[key] or "pullbackhigh")
	return true, ACT_VM_PULLPIN
end

function SWEP:ChooseShootAnim()
	if not self:OwnerIsValid() then return end
	if self:GetOwner():IsPlayer() then
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	end
	local underhanded = self:GetNW2Bool("Underhanded", false)
	local key = underhanded and "throw_low" or "throw"
	self:PlayNadeSequence(self.AnimSequences[key] or "throw")
	return true, underhanded and ACT_VM_RELEASE or ACT_VM_THROW
end

function SWEP:Throw()
	if self:Clip1() <= 0 then return end

	local underhanded = self:GetNW2Bool("Underhanded", false)
	self.ThrowType = underhanded and "low" or "high"

	self:TakePrimaryAmmo(1)
	self:CreateGrenade()

	 
	local animKey = self.ThrowType == "low" and "throw_low" or "throw"
	local seqName = self.AnimSequences[animKey]
	local duration = 0.5

	if seqName then
		local vm = self:GetOwner():GetViewModel()
		if IsValid(vm) then
			local seq = vm:LookupSequence(seqName)
			if seq and seq >= 0 then
				duration = vm:SequenceDuration(seq)
			end
		end
	end

	self:ScheduleStatus(TFA.Enum.STATUS_GRENADE_THROW_WAIT, duration)
end


local HULL_MIN, HULL_MAX = Vector(-3, -3, -3), Vector(3, 3, 3)

function SWEP:CreateGrenade()
	if CLIENT or not self.GrenadeEntity then return end

	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	local ang = ply:EyeAngles()
	local src = ply:GetShootPos()
	local want = src + ang:Forward() * 16 + ang:Right() * 8 - ang:Up() * 2

	 
	 
	local tr = util.TraceHull({ start = src, endpos = want, mins = HULL_MIN, maxs = HULL_MAX, filter = ply, mask = MASK_SOLID })
	local pos = tr.HitPos

	local grenade = ents.Create(self.GrenadeEntity)
	if not IsValid(grenade) then return end

	grenade:SetPos(pos)
	grenade:SetAngles(ang)
	grenade:SetOwner(ply)
	grenade:Spawn()
	grenade:Activate()

	local phys = grenade:GetPhysicsObject()
	if IsValid(phys) then
		local high = self.ThrowType == "high"
		phys:SetVelocity(ang:Forward() * (high and self.ThrowSpeedHigh or self.ThrowSpeedLow)
			+ ang:Up() * (high and self.ThrowLiftHigh or self.ThrowLiftLow)
			+ ply:GetVelocity() * 0.6)
		phys:AddAngleVelocity(VectorRand() * 300)
	end

	if self.SpoonModel then self:SpawnSpoon(pos, ang) end
	return grenade
end

function SWEP:SpawnSpoon(pos, ang)
	local spoon = ents.Create("prop_physics")
	if not IsValid(spoon) then return end

	spoon:SetModel(self.SpoonModel)
	spoon:SetPos(pos + ang:Right() * 2 + ang:Up() * 4)
	spoon:SetAngles(AngleRand())
	spoon:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	spoon:Spawn()
	spoon:EmitSound("nades/f1/m67_spooneject.wav", 65, 100, 0.6)

	local phys = spoon:GetPhysicsObject()
	if IsValid(phys) then
		phys:SetVelocity(ang:Forward() * 80 + VectorRand() * 30 + Vector(0, 0, 100))
	end

	SafeRemoveEntityDelayed(spoon, 5)
end

 
 
 
 
 
 
 
 
 
 
 
 

 
SWEP.VMReplace = nil

if CLIENT then
	 
	 
	local VM_SCALE = 0.71
	local BODY = Matrix()
	BODY:Translate(Vector(0, 0, 1.31))

	 
	 
	local PIN_REST = Matrix({
		{ 0.954, -0.276,  0.117, -0.616 },
		{ 0.299,  0.895, -0.330,  0.512 },
		{ -0.013, 0.350,  0.937,  3.234 },
		{ 0, 0, 0, 1 },
	})
	local PIN = PIN_REST:GetInverse() * BODY

	local SCALE = Matrix()
	SCALE:Scale(Vector(VM_SCALE, VM_SCALE, VM_SCALE))

	 
	local PARTS = {
		{ "Weapon_M84", BODY, { 0, 1, 1 } },
		{ "Spoon_M84",  BODY, { 1, 0, 1 } },
		{ "Pin_M84",    PIN,  { 1, 1, 0 } },
	}

	function SWEP:VMReplaceModel()
		local mdl = self.VMReplaceEnt
		if IsValid(mdl) then return mdl end

		mdl = ClientsideModel(self.VMReplace.model, RENDERGROUP_OPAQUE)
		if not IsValid(mdl) then return end
		mdl:SetNoDraw(true)
		mdl:SetSkin(self.VMReplace.skin or 0)
		mdl:EnableMatrix("RenderMultiply", SCALE)
		mdl.Groups = {
			mdl:FindBodygroupByName("corps"),
			mdl:FindBodygroupByName("cuiller"),
			mdl:FindBodygroupByName("goupille"),
		}
		self.VMReplaceEnt = mdl
		return mdl
	end

	function SWEP:ViewModelDrawn(vm, ...)
		BaseClass.ViewModelDrawn(self, vm, ...)
		if not self.VMReplace or not IsValid(vm) then return end

		local mdl = self:VMReplaceModel()
		if not mdl then return end

		for _, part in ipairs(PARTS) do
			local id = vm:LookupBone(part[1])
			local m = id and vm:GetBoneMatrix(id)
			 
			if m and m:GetScale().x > 0.05 then
				m = m * part[2]
				mdl:SetPos(m:GetTranslation())
				mdl:SetAngles(m:GetAngles())
				for i, g in ipairs(mdl.Groups) do mdl:SetBodygroup(g, part[3][i]) end
				mdl:SetupBones()
				mdl:DrawModel()
			end
		end
	end

	function SWEP:OnRemove(...)
		if IsValid(self.VMReplaceEnt) then self.VMReplaceEnt:Remove() end
		if BaseClass.OnRemove then return BaseClass.OnRemove(self, ...) end
	end
end

